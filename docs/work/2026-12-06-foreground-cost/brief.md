# Brief: Fewer layers between KAF and the game, and less garbage per click and per login
Asked by Krowi (maintainer), 2026-12-06. Source: idea; row 14 of the [deep dive's findings](https://claude.ai/artifact/FV26C1TdnAtb4xPpuGegKe) ([docs/codebase-analysis.md](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/codebase-analysis.md) row 55), widened by the [layers deep dive](https://claude.ai/artifact/PH1yFz95ATDY86TY7nJiYy), which Krowi signed with its work items A, B and C.
Status: done (2026-12-06; signed by Krowi the same day on the layers deep dive: "signed. make 100% pre and posts test keep working"; look approved: "Looks fine, merge")

## What you want and why
Code is now read by agents, not people, so a layer that only renames or reshapes what the game returns should go; a layer stays only when it carries a rule: behaviour, a test seam, or one place for a decision (the deep dive's rule, with Krowi's amendment that a test seam counts as a rule). Two such layers cost players: the info table (`addon.GetAchievementInfoTable`) and the flags object (`Objects/Flags.lua`). A filter click on Expansions makes about 12 MB of garbage on Retail, sorts by Completion or Points about 2 MB per 500 rows, and the login walk about 107 MB on Retail and 105 MB on Mists (headless). Krowi wants them gone, every test that works today to keep working, and the rule written down so no session adds such a layer again.

## Done when
1. **Every test, before and after** (Krowi, 2026-12-06: "make 100% pre and post tests keep working"). Every headless suite on Retail and Classic, and in game every suite but the two observation probes (`scheduler`, `sources`) on Retail and on Mists, run once on the code before any change and once on the finished branch. Every line that passed before passes after; a line's `Recorded` changes only where a point below says so; no new or bumped `Read-GameErrors.ps1` row. Evidence: the before and after summaries in `plan.md`, from `run-tests.lua`, `Run-GameTests.ps1`, `Read-GameTests.ps1`, `Read-GameErrors.ps1`. Headless before-run: done, all green (`plan.md`).
2. **A, the count path and the sorts:** `addon.GetAchievementInfo` returns the game's flags number; `Filters.Validate` reads the game's values into locals and gives the earned state back to the count, so the count asks the game once per listing; `filters:AutoValidate` is gone and its caller looks the filters up once per list; the rules are a list of functions. New `filters` scenarios, per listing or per row so a data patch does not move them: the Expansions recount asks the game once per listing and makes under 0.1 KB of the addon's garbage per listing; a sort by Completion or by Points makes none. Evidence: `run-tests.lua "$PWD" filters` on both clients, `Recorded` equal to `Target`; in game, the same scenarios' garbage and milliseconds before and after, in `plan.md`.
3. **B, the login walk:** the walk reads the game's `GetAchievementInfo` into locals, builds no placeholder strings, and still marks an achievement the game does not know as `DoesNotExist`; the saved-data writers take values; the import, the three exports, the debug tooltip, `/kafait` and migration 1's context read the values they need; `addon.GetAchievementInfoTable` and `Objects/Flags.lua` are gone. New scenarios: the walk's info reads make no garbage per id (headless), and one walk over a fixed model writes the same `KrowiAF_Achievements`, `KrowiAF_SavedData` points and criteria list before and after (a fixture recorded from today's code). Evidence: the scenarios on both clients; in game, the addon's memory rise over one walk (the Data Manager's re-walk) before and after, in `plan.md`.
4. **C, leftovers:** `addon.GetActiveCovenant` and `Objects/Tab.lua` are gone (the tabs are plain tables); the commented-out code inside `addon.GetAchievementInfo` is gone. Evidence: the diff; the suites of point 1.
5. **The rule is written down:** a bullet under Code style in `CLAUDE.md` (the deep dive's text), and a `dropped-layers` lint rule with a list file that fails on `GetAchievementInfoTable` and `Objects.Flags` in addon code, listed in `.claude/tools/README.md`; section 7 of `docs/codebase-analysis.md` and row 55 updated. Evidence: `Check-Repo.ps1` 0 errors; the rule fails on a planted use (shown in `plan.md`).
6. **Reviews:** `Check-Repo.ps1` 0 errors; `/code-review` and `krowi:taint-reviewer` findings fixed or listed in the PR; a changelog line under `### Changed`.

## Decisions
**Taken by Krowi on the layers deep dive (2026-12-06), all as recommended:**
1. A test seam counts as a rule: `addon.GetAchievementInfo`, `addon.GetAchievmentName`, `addon.GetPreviousAchievement` and the files' `game` tables stay; a seam only forwards the game's values unchanged.
2. Row 14 drops the flags object instead of sharing one per flags value (replaces this brief's earlier draft decision).
3. The login walk is fixed now, not in the rebuild.
4. The rule goes in `CLAUDE.md` under Code style, plus a lint rule for the dropped names.
- Row 14's own two decisions follow from the signed items: fix now (A), and sort keys and the search pause stay out (A has neither); the after-runs time them, as the draft planned.

**Decided by the session**
- **One branch and one PR for A, B and C**, built in that order, each its own commits. Krowi's "100% before and after" makes the full in-game runs the costly part; one before-run and one after-run on each client cover all three instead of three pairs.
- **The walk calls the game's `GetAchievementInfo`; every other caller keeps `addon.GetAchievementInfo`**, which returns the flags as a number (0 for an id the game does not know), so no bit test sees nil and the suites' fakes still reach every reader.
- **The account-wide test is Blizzard's own** `bit.band(flags, ACHIEVEMENT_FLAGS_ACCOUNT) == ACHIEVEMENT_FLAGS_ACCOUNT` (defined on Retail, Mists and Titan); the criteria progress bar `EVALUATION_TREE_FLAG_PROGRESS_BAR`; the tracking bit a local constant in `Data/AchievementCache.lua`, since Blizzard has none.
- **The debug tooltip and `/kafait` print the game's values by their return names**, the one place a named dump is the point.
- **`KrowiAF_orig*` stays** until Khamul's plugin is checked (Out of scope).
- **The obtainable state is left as it is** (the draft's reason: measured in the after-runs, a later item if the numbers ask for it).

## Rollout
1. The signature (given on the deep dive).
2. Headless before-run (done) and the in-game before-run on Retail, then Mists, on today's code. Only when the PC is free (Needs you).
3. Build test first: the new scenarios with `Recorded` at today's numbers and the saved-data fixture, then A, B, C, the rule and the lint rule.
4. Headless suites on both clients, `Check-Repo.ps1`, `/code-review`, `krowi:taint-reviewer`.
5. Krowi's look (Needs you), then the in-game after-run on Retail, then Mists.
6. PR, merge, back to `main`.

## Undo
Revert the PR. Nothing is migrated and no saved shape changes; the client runs leave each client's AddOns folder on the last deployed build, which the next deploy of `main` replaces.

## Areas of concern
- Data leaving the machine, money, anything irreversible: none.
- Live devices: the game client on Krowi's PC, one client at a time, only with Krowi's yes or 5 idle minutes.
- Taint and secret values: no Blizzard function, frame, hook or event changes; the row draw and the list frame change only in how they read values (`krowi:taint-reviewer` runs); achievement info is not a secret value.
- Retail, Mists and Forever: both clients get the same change and both are run before and after; the constants exist on Titan too; KAF does not load on Forever.
- Plugins and skins: none of the changed names is part of `KrowiAF.*`; GW2_UI and ElvUI call `addon.GetAchievementInfo` and `achievement:GetObtainableState`, which keep their shape (flags were never read there).
- Saved variables and migrations: the walk and the import write `KrowiAF_Achievements` and points as today (the fixture scenario proves it); migration 1's context reads the flag another way, its result unchanged; no migration added.
- Every locale: no new text.
- The data snapshots and the headless pipeline: unchanged; the headless stubs of the info table move to the game's `GetAchievementInfo`.
- Background jobs that allocate: the earn refresh and the world map button's counts run the count path and allocate less; no job added.
- Embedded libraries: none.
- Player-facing text: one changelog line.
- Shared code and the data API: `Filters.Validate` gains a second return value; the saved-data writers' parameters change (internal, no plugin calls them).
- Departure from an instruction file: the repo playbook runs only the suites a change can reach; Krowi asked for every suite before and after for this work, so this brief runs them all.

### Rules nothing enforces
- Krowi is asked before a client start when there was input in the last 5 minutes.
- A seam only forwards: the lint rule catches the two dropped names, not a new reshaping layer; `/code-review` and the `CLAUDE.md` bullet carry it.

## Needs you
- When the PC may be used for the client runs, if it is not idle: about 15 to 20 minutes per client per run, Retail then Mists, before and after (about 1.5 hours in all).
- A look at the window on Retail after the build (nothing should look different): one screenshot page.
- Only if a test that passed before fails after and cannot be fixed in code: the line, and what to do.

The signature covers: the branch `fix/2026-12-06-foreground-cost` and its worktree; the changes named above in `Globals.lua`, `Filters.lua`, `Objects/`, `Data/AchievementCache.lua`, `Data/SavedData/AchievementData.lua`, `Features/DataManager/Transfer.lua`, `Options/General.lua`, `Settings/Migrations.lua`, `Gui/` (row draw, list frame, objectives, tracking slots, debug tooltip), `Options/Window/Help/ShowMe.lua`, `Api/TabDataApi.lua`, `Tests/`, `.claude/tools/` (headless model and the lint rule), `CLAUDE.md`, `docs/`, the changelog; deploys to Retail and Mists; client starts by the kit; the in-game runs; the push, the PR and its merge.

## Out of scope
- `KrowiAF_orig*` (public globals beside the data API) until Khamul's plugin is checked; sort keys and the search pause; caching the obtainable state; setting `achievement.IsAccountWide` in the walk (a visible change, the deep dive's "found in passing"); `SaturationStyle`, the row draw's two fetches, `ReadNestedKeys` in the version filter and the `GetAchievmentName` spelling (rebuild).