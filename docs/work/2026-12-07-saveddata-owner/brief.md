# Brief: an owner for KrowiAF_SavedData
Asked by Krowi (maintainer), 2026-12-07, from a comment on [KAF deep dive: how it is built](https://claude.ai/artifact/FV26C1TdnAtb4xPpuGegKe) (ranked finding 15, "SavedData has no owner", until now "Fold into rebuild"); split from the migration runner's restructure, which a sibling session takes. Fits [KAF rebuild: plan and decisions](https://claude.ai/artifact/CeUrvtctAgvHJmQJvZM11P).
Status: signed (Krowi, 2026-12-07: "Signed")

## What you want and why

`KrowiAF_SavedData` is the addon's one account-wide table for everything that is not a setting: the characters and their points, the excluded achievements, the registered tabs, window places, the event reminders' "already shown" lists, the Pop Out's open windows. The settings moved into a declared store in November (`Settings/`, `addon.Settings` by key, enforced by the `settings-direct` and `settings-keys` lint rules); this table did not. Nothing declares its keys and 30 files read or write it directly (about 125 lines, comments and tests not counted).

What that costs, today:
- **A shape change starts with a grep.** Migration 1 (`Settings/Migrations.lua:59-60`) had to list 10 dead keys by hand, and the list is incomplete: a census of the 14 saved files on this PC (6 clients, counts only) found `Characters`, a key from KAF's first versions that no code reads and no migration removes.
- **New keys appear unowned.** The census and a read of the code found 17 keys today's code writes, one more than the deep dive counted: `PopoutLifecycleLog` (Pop Out's forensic log, 99.3) is written through a local alias (`Features/PopOut/AchievementPopout.lua:27-32`), so a grep for `KrowiAF_SavedData.<key>` misses it.
- **Who may change what is unclear.** `CharacterList` is written by the data layer, the Data Manager's import and its delete; `Tabs` by the public tab API and the window; three files create the table itself on first use (`Api/TabDataApi.lua:166`, `BrowsingHistory.lua:10`, `Data/SavedData/CharacterData.lua:7` for its key).

The outcome you want: every key of `KrowiAF_SavedData` has one declared owner, written down once in the code, and a lint rule keeps it that way. **A player notices nothing**: no key moves, no value changes, no file grows.

### The keys and their owners

What today's code writes (`Find-Symbol.ps1 KrowiAF_SavedData` and a sweep for bare references, which found the two aliases), and where each key belongs. "Files" counts the non-test files that name it.

| Key | Files | What it holds | Owner |
|---|---|---|---|
| `CharacterList` | 10 | each character's name, realm, class, faction, points, Ignore flag | the data layer, `Data/SavedData/CharacterData.lua`; the Data Manager feature and the tooltips use it through that owner |
| `ExcludedAchievements` | 4 | the achievements the player excluded | the data layer, `Data/SpecialCategories.lua` |
| `Tabs` | 8 | every tab ever registered (addon, tab, binding), by index; `window.microButtonTab` and `tabs.order` store indexes into it | the tab registry, `Api/TabDataApi.lua` |
| `TabKeys` | 3 | the tabs' display names, in the same order | the tab registry |
| `RememberLastPosition` | 5 | the achievement window's, calendar's and text frames' last places | the window shell, `Gui/Gui.lua` |
| `FirstTimeSetUp` | 1 | one-time steps done (tabs switched, Y binding moved) | the window shell, `Gui/Gui.lua` |
| `OptionsWindow` | 1 | the options window's place, size, last section (kept by the Krowi_Options library) and the sections seen | the options window, `Options/Window/Window.lua` |
| `ActiveEventPopUpsShown`, `ActiveEventChatMessagesShown`, `UpcomingCalendarEventPopUpsShown`, `UpcomingCalendarEventChatMessagesShown` | 1 each | which reminders were shown, until the event ends | the Event reminders feature, `Features/EventReminders/AlertSystem.lua` |
| `EventObservations` | 1 | the order the event watcher saw per region | the Event reminders feature, `Features/EventReminders/Data/EventObserver.lua` |
| `AchievementPopouts`, `LastPopoutPosition`, `PopoutHideDebug`, `PopoutLifecycleLog` | 1 each | open pop-outs, the last place, two debug logs | the Pop Out feature, `AchievementPopout.lua` |
| `Verifications`, and on unmigrated files `Build`, `Version`, `Fixes` | 1 | the old data integrity manager's marks | the migration runner only, which clears them |
| `BrowsingHistory` | 1 | nothing: set to nil at every load since 100.3 | retired |

On disk, read by nothing: the 10 keys migration 1 deletes and `AlertSystem` (still on files whose client has not logged in since 107), and `Characters` (1 of the 14 files), which nothing deletes.

## Done when

For the recommended options; a different answer changes this list before the signature.

1. **One owner declares every key.** A new file, `Settings/SavedData.lua`, loaded right after the settings store, holds the account table's owner: each key declared once with its owner, the migration runner's keys and the retired keys listed. A feature declares its own keys while its files load, not in `Start`, so a switched-off feature's data is still known. Shown by a headless scenario: the declared keys equal the 17 the code writes, and Event reminders' and Pop Out's keys are declared with both features off.
2. **A lint rule keeps it so.** `saved-data`, modelled on `settings-direct` and `settings-keys`:
   - no `KrowiAF_SavedData` outside the owner, `Settings/Migrations.lua` (which works on raw tables by design), `Tests/` and `.claude/`;
   - every key named through the owner is declared; every declared key has an owner use or an ignore entry;
   - today's direct accesses are listed in `.claude/tools/Check-Repo.ignore`, one entry per file and key, so a new `KrowiAF_SavedData.<key>` in an old file fails too;
   - the bare references, where no key is written next to the name, are entries of their own: the two lazy creations (`Api/TabDataApi.lua:166`, `BrowsingHistory.lua:10`), the Pop Out's aliases (`AchievementPopout.lua:10`, `:27`) and the event watcher's (`EventObserver.lua:229`). A key added through one of them escapes the rule, as `PopoutLifecycleLog` did; the debug report (3) is the backstop for that.

   The owner's accessor ships now with its tests and no callers; the first conversion is its first caller. Shown by the rule passing on the tree and failing on a planted access (run in the scratchpad, not committed), and by its line in `.claude/tools/README.md`.
3. **A key nobody declared is reported, never deleted.** With debug info on, the load prints each undeclared top-level key once. Shown by a headless scenario on a saved table holding `Characters`: the log names it, and the key is still there after the logout save. Deleting needs a numbered migration (decision 3).
4. **The player notices nothing.** No access changes its behaviour in this step. Today's code already changes the table at every load (`BrowsingHistory.lua:11` drops its key, the Pop Out's log adds a line, the shown-lists are pruned, migration 1 clears an unmigrated file), so the proofs compare `main` with the branch, not before with after:
   - Headless: the same saved input, a model of the census' keys, booted and logout-saved on `main` and on the branch gives the same table (Retail and Classic).
   - In game, Retail and Mists, the same character: a `/reload` on the `main` build and then on the branch build gives the same top-level key set (the census script, counts only), and `Read-GameErrors.ps1` shows no new row.
5. **The docs follow:** the `saved-data` rule in `.claude/tools/README.md`; the *Saved variables* section of `CLAUDE.md` gets one line naming the owner; `docs/architecture.md`'s load order names the new file; the deep dive's finding gets a row in `docs/codebase-analysis.md` with its status, and the grandfathered files a backlog line for the rebuild areas.
6. **Checks:** `Check-Repo.ps1` (whole tree, since the rule is new) clean; the headless suites the change can reach, green on Retail and Classic (`store`, `settings`, `features`); `/code-review` findings fixed or listed in the PR.

## Decisions

### Decision 1: where the keys live

In game nothing changes with any option; this decides where the next person who changes a key has to look, and what a change costs.

1. **(Recommended) One declared owner, every key stays where it is.**
   - Player sees: nothing.
   - Cost: one small file and the declarations; no migration. The table above becomes the code's own list.
   - Each key keeps its owner's name in the declaration, so the core never names a feature (the feature declares its own keys, `.claude/rules/features.md`).
2. **The places into the settings store** (`RememberLastPosition`, `LastPopoutPosition`, as account values).
   - Player sees: nothing, if the migration is right.
   - Cost: a migration that moves them, with its own undo; and the store's rules do not fit them. A place has no default, no option row writes it, and the store saves only the difference from a default. `OptionsWindow` cannot move at all: the Krowi_Options library keeps its own keys in that table.
3. **Each feature's keys under a namespace of its own** (`KrowiAF_SavedData.EventReminders.*`).
   - Player sees: nothing.
   - Cost: a migration for 9 keys whose only gain is a grouping the declarations already give.

Without a decision, the next key is added the way `PopoutLifecycleLog` was, and the next migration starts with a grep again.

Recommendation: 1. It solves what the finding names, the owner and the list, without moving a byte of anyone's saved file.

Answer: option 1 (Krowi, 2026-12-07: "Yes, option 1").

### Decision 2: how far the first step goes

Today about 125 lines in 30 files read or write the table directly. The question is whether they move to the owner now or as each area is rebuilt.

1. **(Recommended) Declare everything now, convert the files as their areas are rebuilt.**
   - The owner, the declarations and the lint rule land now. Today's direct accesses are listed in the ignore file, and a file leaves that list when the rebuild, or any work item that reshapes its key, converts it.
   - Player sees: nothing.
   - Cost: a headless change plus one `/reload` check per client, about half an hour of client time. The ignore list is the grep, written down, and the lint keeps it true.
   - Fits the rebuild plan: in place, one area at a time; the window shell area decides `Tabs`, `TabKeys` and `RememberLastPosition` (Mists keeps the old shell, so those keys stay readable by it).
2. **Convert all 30 files now.**
   - Player sees: nothing, if nothing slips.
   - Cost: a diff across the window, tooltips, options, data layer and two features. It owes a taint review and the in-game suites on Retail and Mists, about 1 to 2 hours of client time, and the rebuild reshapes most of those areas again.
3. **Nothing now; fold it into the rebuild as before.**
   - Player sees: nothing.
   - Cost: nothing now. Every new key until the rebuild lands unowned, and every shape change starts with a grep.

Recommendation: 1. It stops the problem from growing now at almost no client time, and leaves the conversions to the areas that reshape their keys anyway.

Answer: option 1 (Krowi, 2026-12-07: "Yes, option 1").

### Decision 3: the retired keys (decided by the session)

`Characters` and `BrowsingHistory` are read by nothing, and the 10 keys migration 1 deletes already go when each file migrates. This work writes them into the owner's retired list and deletes nothing. The next work item that needs a numbered migration also deletes the retired list; it builds on the list runner the sibling session is restructuring (`Settings/Migrations.lua`), once that has merged, and moves `BrowsingHistory.lua`'s per-load nil into it. A migration only for `Characters`, one key on one PTR file, would cost a migration number and its tests for no player gain.

### Mechanics (decided by the session)

- **Where the table is created:** the owner's load at `ADDON_LOADED`, right after the migrations, before the tab registry's and the features' first use. Every session already creates it at that point today (`KrowiAF.RegisterTabDataOptions` runs at `ADDON_LOADED` for every player), so no file changes shape. The two lazy creations (`Api/TabDataApi.lua:166`, `BrowsingHistory.lua:10`) stay, since suites that load one module without a whole boot rely on them; each goes when its file converts.
- **The owner hands out the live table, it does not wrap each read.** `CharacterList[guid].Ignore` is read per achievement while the login cache is built (`Data/AchievementCache.lua:72`, `Data/SavedData/AchievementData.lua:71,79`) and iterated on every tooltip hover. A getter per read would add a call on a hot path and would be a layer that only renames (`CLAUDE.md`, *Call the game directly*). Callers fetch the table once per operation, never across a `Set` that replaces it (`ExcludedAchievements` is cleared by setting it to nil).
- **A key absent today stays absent** until the moment today's code writes it: the owner does not create declared tables up front (the excluded list and the Pop Out's position are nil until first used, and the tests check that).
- **Tests are exempt from the rule**, as from `feature-boundary`: the in-game suites and the headless runner set and inspect the global directly to build their states (about 20 places in `run-tests.lua`).
- **The owner's name:** `addon.SavedData`. The existing `addon.Data.SavedData` (the load of the character list and the achievement records) keeps its name in this step; the two can merge when the data layer is rebuilt.

## Rollout

1. Branch `feature/2026-12-07-saveddata-owner` (this one), built in a kit worktree (`New-Worktree.ps1`): the worktree this brief was drafted in has no `Libs/`, so the headless pipeline cannot run there. `plan.md` from the signed brief.
2. The owner file, the declarations, the debug report of undeclared keys, the headless scenarios.
3. The `saved-data` rule, its ignore entries, the docs.
4. Checks: `Check-Repo.ps1`, the headless suites, `/code-review`.
5. In game, Retail then Mists: `Deploy.ps1 -WhatIf`, deploy, `/reload`, `Read-GameErrors.ps1`, the key census before and after (client start only under the kit's idle rule).
6. PR, merge by the session; back to `main`, worktree and branch removed.

No release gate: nothing a player sees changes, so no changelog line.

## Undo

- Steps 2 and 3: revert the merge. Nothing on disk changed, so a revert leaves every saved file valid for both builds.
- No migration in this work, so nothing one-way.

## Areas of concern

- **Data leaving the machine:** none. The census reads saved files locally and keeps counts only; no saved file or value goes into the repo, a PR or a message.
- **Money, live devices:** none.
- **Anything irreversible:** none; no key is deleted or moved.
- **Taint and secret values:** none; no Blizzard frame, hook or protected API is touched. The owner is plain Lua on the addon's own table.
- **Every client the TOCs claim** (Retail, Mists; KAF does not load on Forever yet): the same code on both; checked by the in-game `/reload` on each.
- **Blizzard API changes:** none.
- **Other addons on the same frames, plugins and skins:** none. Plugins register tabs through `KrowiAF.RegisterTabDataOptions`, which keeps its behaviour; `Compare-SavedSettings.ps1` and `saved-settings.lua` read `Tabs` by path and keep working because it does not move.
- **Saved variables and migrations:** the subject. No shape change and no migration (decision 3); declarations only.
- **Every locale:** none; no player-facing text. The debug report is a debug line, like the migration runner's, untranslated.
- **Embedded libraries:** Krowi_Options keeps writing its keys into `OptionsWindow`; nothing in `Libs/` changes.
- **The data snapshots and the headless pipeline:** the pipeline boots the owner; the snapshots do not change.
- **Background jobs that allocate:** none added. The undeclared-key report runs once at load, only with debug info on.
- **Player-facing text:** none.

### Rules nothing enforces

- A grandfathered file is converted when its area is rebuilt (decision 2): the ignore list shows what is left, nothing forces the pace.
- A key is deleted only by a numbered migration: the owner never deletes, but nothing stops a future file under `Settings/` from doing so; review checks it.
- Callers do not keep the table across a `Set` that replaces it: a review checks it.
- A key added through one of the grandfathered bare references is not caught by the lint rule; only the debug report shows it, and only to someone with debug info on.

## Needs you

- The signature, after decisions 1 and 2.
- Nothing after that unless a client start falls in a time you were at the PC (the kit's 5-minute rule): then one question before the in-game `/reload` runs.

The signature covers: the branch and its pushes, the files above, the headless and in-game runs named, the PR and its merge, and the worktree's removal after. It also approves the harness part of the build plan (the kit's rule for harness work): the `saved-data` lint rule in `.claude/tools/Check-Repo.ps1`, its entries in `Check-Repo.ignore`, its line in `.claude/tools/README.md` and the one line in `CLAUDE.md`, exactly as Done when 2 and 5 describe them.

## Out of scope

- **Converting the 30 files** to the owner (decision 2): each with its rebuild area.
- **Deleting retired keys** (decision 3): with the next numbered migration, on the list runner.
- **The migration runner's restructure:** the sibling session's work item.
- **`KrowiAF_Achievements`**, the per-achievement records: a separate saved variable, already owned by `Data/SavedData/AchievementData.lua`. Also `KrowiAF_DebugTable` and `KrowiAF_MapVerifier`.
- **`PopoutHideDebug` grows without end** (one stack per achievement ever popped out): already in `docs/backlog.md`.
- **`TabKeys` saves the tab names in the language of the first registration** (`Api/TabDataApi.lua:32`), so the tab priority dropdown may keep old names after a language change. Seen while mapping, not checked in game: a backlog line at stage 6.