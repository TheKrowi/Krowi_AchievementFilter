# Brief: a filters suite, then the filter and search bugs
Asked by Krowi (maintainer), 2026-12-05. Source: the deep dive's work item 2 ([docs/backlog.md](../../backlog.md), "From the deep dive", item 2), rows 36, 37, 38, 50 and 56 of [docs/codebase-analysis.md](../../codebase-analysis.md).
Status: signed (Krowi, 2026-12-05)

## What you want and why

No scenario checks a filter rule, a sort or a search match (row 56), and four bugs live in that code. What a player sees today, on Retail and Mists Classic alike:
- **Search ignores "Exclude Excluded achievements"** (Options > Search, on by default): an achievement the player excluded still shows in the search preview and results (row 36).
- **Earned By "Character only" does not reach the counts.** The rows follow it, but the category bars, the Summary and the world map button still count what other characters earned as done. Picking another Earned By redraws the rows only; the bars keep their old numbers until something else recounts (row 37).
- **With Search Criteria on** (off by default), the criteria part of a search ignores the first letter typed ("xlevel" finds criteria with "level"), and the results come in a different, random order on every search instead of by name (row 38).
- **Filter state leaks** (row 50):
  - A category that ignores the faction filter (a plugin's) also loses Collapse Chain once its bar has been counted: chains show every step.
  - Picking a Sort By on the all-tabs filters cancels the recount other tabs were waiting for, so a tab can keep stale bar numbers.
  - With "Only search filtered" on, typing a name that matches an achievement in no category gives a Lua error and no results.
  - `Refresh` and `Ignore`, two working flags, are written into the saved filter profile (see D1).

The outcome: a `filters` suite that pins down today's rules, sorts and search matches, then each bug fixed test first, so the scenario shows the old behaviour turning into the wanted one.

## Done when

1. **A `filters` suite exists**: `Tests/Filters.lua` registered in `Tests/Files.xml`, `suites.filters` in `.claude/tools/headless/run-tests.lua`, a row in `Tests/README.md`, and `filters` in `.claude/release-gate.ps1`'s suite list. Scenarios:
   - **rules:** each of `Filters.Validate`'s 18 rules on a fake achievement that only that rule rejects, plus Always Show Completed and Always Visible;
   - **sorts:** Default, Default reversed, Name, ID, Completion and Points on a fixed set;
   - **search:** a name match, an id match (`#`), a criteria match (`@`);
   - **the bugs:** one scenario per bug listed above, `Recorded` the buggy behaviour, `Target` the wanted one.
   Shown by: the suite committed before any fix, green headlessly on Retail and Classic with the bug scenarios open.
2. **Search leaves excluded achievements out** while "Exclude Excluded achievements" is on, in the preview, the results, `#` and `@` searches. Shown by: its scenario, `Recorded` = `Target`.
3. **Earned By reaches the counts:** with "Character only", a category's bar, the Summary and the world map button count only what this character earned; the Watch List with "Ignore filters" too. Picking an Earned By recounts every tab's bars. Sort By > Completion sorts by the same completion (D2 B). Shown by: three scenarios (the count; the recount after a pick; the Completion sort under "Character only"), `Recorded` = `Target`; the `progress` and `earned` suites still green.
4. **Search Criteria matches the whole query** and the results come sorted by name, with or without criteria, also for `@`. Shown by: two scenarios, `Recorded` = `Target`.
5. **The leaks are gone:** the working flags `Refresh` and `Ignore` live outside the saved filter profile, and migration 3 deletes the old ones from every saved filter profile (D1 B, proven in the `settings` suite); `Filters.Validate` writes nothing into a category's `IgnoreFilters`; a Sort By pick leaves the other tabs' pending recounts alone; "Only search filtered" with an uncategorised match gives no error. Shown by: three scenarios, `Recorded` = `Target`.
6. **Headless green on both clients**: the `filters`, `progress`, `earned`, `special`, `navigation` and `plugins` suites (those the changed files reach), and `Check-Repo.ps1` without errors.
7. **Reviewed**: `krowi:taint-reviewer` (GUI code changes) and `/code-review`; findings fixed or listed in the PR.
8. **A pushed branch with an open PR**, not merged: it waits for the in-game runs.
9. **The in-game checks are owed in `plan.md`**, all before the PR merges: the before-run of `filters` on the suite commit, then `filters` and the affected suites on Retail and Mists after the fixes, `Read-GameErrors.ps1` clean.
10. **The docs follow**: the 107.2 changelog's Fixed lines, the backlog's item 2, rows 36, 37, 38, 50 and 56 of `docs/codebase-analysis.md`.

## Root cause

- **Row 36:** the search's three checks read `achievement.Excluded` (`Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua:113, 149, 192`); the field has been `IsExcluded` since 6f688631 (2022-11-20), as `Filters.lua:241` reads it. `Excluded` is always nil, so nothing is left out.
- **Row 37:** `addon.GetAchievementNumbers` (`Globals.lua:65-87`) asks `Filters.Validate` whether an achievement shows, then counts it as done from a second `addon.GetAchievementInfo` call: the account's completion. `Validate` (`Filters.lua:280-283`) works out the Earned By completion (`WasEarnedByMe` for "Character only") but keeps it to itself. Earned By's radio (`FilterButtonMixin.lua:217-219`) passes no `checkTabs`, so `OnRadioSelect` (`:121-124`) writes the value and calls only `KrowiAF_AchievementsFrame:ForceUpdate()`: no tab is marked for a recount and the categories and Summary are not redrawn.
- **Row 38:** `SearchCriteria` cuts the first character (`string.sub(text, 2)`, `BoxFrameMixin.lua:191`) to drop the `@` prefix, but the plain search calls it too (`:216`) with no prefix. The merged results go through `DistinctTable` (`:159-170`), which rebuilds the list from a `pairs()` walk over a set of tables: an order by address. Only the search without criteria sorts by name (`:217-220`), by `achievement.Name`, a field only the name search sets (`:126`).
- **Row 50:**
  - `Filters.Validate` writes `CollapsedChainFilter` into the `ignoreFilters` table it was given (`Filters.lua:284-285`); a count passes `ignoreCollapseSeries = true` (`Globals.lua:69`) with the category's own `IgnoreFilters` (`Objects/Category.lua:142`), so after one count that category's table says "ignore Collapse Chain" for good.
  - `SetSelected` (`FilterButtonMixin.lua:80-84`) writes `Refresh = refresh` into every tab when the all-tabs filters change; a radio passes `false` (`:122`), which overwrites a `true` another change left.
  - The search's "Only search filtered" calls `category:GetTree()` on `achievement:GetMergedCategory()` or `achievement.Category` (`BoxFrameMixin.lua:116-122`), both nil for an achievement in no category; a tree whose top has no tab (`addon.Tabs[...]` nil) errors the same way.
  - `Refresh` is written on the tabs' filter tables (`FilterButtonMixin.lua:75, 83`, `Data/Data.lua:132`, `Gui/Gui.lua:461`) and `Ignore` on the profile (`Filters.lua:303, 330`); both tables are the settings store's `filters` object, which saves every field its default lacks (`Settings/Store.lua:48-60, 360-366`).

## Decisions

**D1. The saved `Refresh` and `Ignore` flags: in this work, or split off?**
`Refresh` (a tab waits for a recount) and `Ignore` (the Watch List ignores filters) are working flags that end up in the player's saved filter profile. A player notices almost nothing: the one effect is that after logging out with the Watch List open and "Ignore filters" on, the first counts after the next login, before the window opens, ignore the filters.
- **A (recommended): split it off** into a backlog line of its own (row 50 keeps that part open). You notice nothing now. Cost: the flags stay in saved files a while longer.
- **B: do it here.** The flags move out of the saved profile, and a new saved-variable migration (number 3, `Settings/Migrations.lua`) deletes the old ones from every filter profile. You notice nothing in game. Cost: a migration, which runs once and one way (undo: the old code makes the flags again when it needs them, so a revert is safe), the `settings` suite's fixtures touched, and code next to the profile-switch session's (window and settings store).
- Without a decision: B's part of row 50 stays undone without a record.
- Recommendation A: it is the only part with a saved-variable change and the only one that sits next to another session's work; the rest of row 50 has no saved effect.
- **Answer: B** (Krowi, 2026-12-05).

**D2. Should Sort by Completion follow Earned By too?**
Sort By > Completion puts done achievements first by the account's completion, also with "Character only". The rows and, after this work, the counts follow Earned By.
- **A (recommended): leave the sort as it is** here, with a scenario that records it, and a backlog line. You notice: with "Character only", Completion still sorts an alt's achievements as done. Cost: none now.
- **B: the sort follows Earned By too**, from the same completion the counts use. You notice: with "Character only", what this character did not earn sorts with the not-done ones. Cost: a few lines; the `Completion` sort scenario changes.
- Without a decision: A.
- Recommendation A: the smallest change that fixes what row 37 reports; B is a small separate step if you want it. Collapse Chain also looks at the account's completion to pick a chain's step; it stays as it is (out of scope).
- **Answer: B** (Krowi, 2026-12-05): rows, counts and the sort agree.

**Decided by the session:**
- **One completion for rows and counts.** `Filters.lua` gets one function that gives an achievement's completion under Earned By (the account's, or `WasEarnedByMe` for "Character only"), and both `Validate` and `GetAchievementNumbers` use it. `Validate` returns at `Ignore` and `AlwaysVisible` before it works out completion, and the Watch List with "Ignore filters" counts through that path, so the count cannot take the completion from `Validate`. "Character / Account" stays the account's completion for filtering and counting, as today: it only changes the rows' look (`AchievementButtonMixin.lua:464-476`).
- **The recount on an Earned By pick** marks every tab for a recount and redraws the categories, the rows and the Summary, as a checkbox does (`UpdateAchievementFrame`). A Sort By pick still only redraws the rows, and no longer writes `Refresh = false`: a radio sets `Refresh` only to `true`, never back.
- **`Validate` keeps the collapse flag in a local**, not in the caller's table and not in a new table per call (it runs for every achievement of every count).
- **The search gets a seam:** `GetSearchResults` stays local, and the mixin exposes it as `KrowiAF_SearchBoxFrameMixin.GetResults(text)` (no frame needed), so the suite asks for results without typing into the box. In game the scenarios use fixed real achievements and take the query from the game's own name at run time, since search reads the game's `GetAchievementInfo` and a fake id never matches; labels carry ids and counts only, the same in every language.
- **Sorting the merged results:** by name as the game gives it (the name search's own `a.Name < b.Name`, case kept), then by id for equal names, for the plain search with criteria and for `@`. The name comes from the search's own `GetAchievementInfo` call, not from a field on the achievement.
- **"Only search filtered" for an achievement in no category, or under a tree without a tab,** checks it against the all-tabs filters (the filter menu's Achievements part), the filters it would meet anywhere.
- **The suite runs on the whole-addon load of `options-env.lua`** (its own load, so its setting changes reach no other suite), with the game's `GetAchievementInfo` and the window frames the code calls modelled. In game it changes the player's Earned By, Search Criteria and "Only search filtered" only for a step and puts each back, also when a step errors.

## Rollout

1. This branch (`feature/2026-12-05-filters-suite`) and worktree; the work folder.
2. The suite, every bug scenario `Recorded` with today's behaviour, green headlessly on both clients; committed on its own (the before-run's commit).
3. One fix per commit, each flipping its scenarios' `Recorded` to `Target`: search's excluded field; Earned By's counts and recount with the radio leak; Search Criteria's query and order; `Validate`'s collapse flag; the uncategorised search. Then the saved flags (D1 B): the flags out of the saved profile, and migration 3 with its scenarios in the `settings` suite. The Completion sort on the Earned By completion (D2 B) rides with the Earned By commit.
4. The checks: the suites in Done when 6, `Check-Repo.ps1`, `krowi:taint-reviewer`, `/code-review`.
5. The changelog, the backlog and the analysis rows; `plan.md` with the owed in-game checks.
6. Push, open the PR, do not merge.
7. **Gated, later, not this session:** the in-game before-run on the suite commit, then the in-game suites on Retail and Mists; the PR merges after them. No release: 107.2 ships through `krowi:release` on your go.

## Undo

- Before the merge: close the PR and delete the branch.
- After the merge, before a release: revert the merge commit. Migration 3 is not undone and needs no undoing: it only deletes flags no code needs from saved files; a revert of the code is safe without undoing it, since the old code writes the flags again when it uses them.

## Areas of concern

- **Data leaving the machine:** the pushed branch and the PR on the public repo. No secrets.
- **Money, live devices:** none.
- **Anything irreversible:** none; the in-game steps put back every setting they change.
- **Taint and secret values:** the changes are addon-only: the addon's own filter tables, the addon's search box mixin and filter button mixin, no Blizzard frame, hook, CVar or protected call; `krowi:taint-reviewer` on the diff since GUI files change.
- **Retail, Mists and Forever:** headless on Retail and Classic now; in game on Retail and Mists later. KAF does not load on Forever.
- **Plugins and skins on the frames involved:** plugin categories with `IgnoreFilters` (row 50) get their Collapse Chain back; `Api/` and plugin callers of `Filters.Validate` and `GetAchievementNumbers` keep their signatures.
- **Saved variables and migrations:** migration 3 (D1 B) deletes `Refresh` and `Ignore` from every saved filter profile, once and one way (see Undo); the `settings` suite proves it. Checked 2026-12-05: neither peer branch (`fix/2026-12-05-profile-switch`, `feature/2026-12-05-event-timeline`) changes `Settings/Migrations.lua` or `Settings/Store.lua`.
- **Every locale:** no new phrases. Search with Search Criteria compares lower-cased strings as today.
- **The data snapshots and the headless pipeline:** no data change; the snapshots do not move.
- **Background jobs that allocate:** none added; `Validate` stops creating a table when it is given none (`ignoreFilters or {}`).
- **Departures from the playbook (the client is not available to this session):**
  - **The before-run comes after the fixes are built**, not before: the playbook wants the in-game run of the suite green before the fix starts. It runs later on the suite's own commit (step 2), which holds today's code, so it still checks the `Recorded` values against the game before the PR merges.
  - **The `Recorded` values are headless observations, not yet verified in game**, until that run.
  - **No look check:** nothing changes on screen except what the fixed behaviour shows.

### Rules nothing enforces

- Run only the suites the change can affect (Done when 6 lists them).
- Harness work has its plan approved before the build: adding `filters` to `.claude/release-gate.ps1` is a harness change, which this signature approves. From then on a release needs a green in-game `filters` run on Retail and Mists, like every other suite.
- The in-game before-run, here after the build (above).
- The style of the changelog lines.

## Needs you

- The signature (D1 and D2 answered).
- Nothing else in this session: the PR stays open for the in-game runs, which a session with the client runs on your go (`plan.md` lists them).

The signature covers: this branch and worktree, the files in Rollout, the headless runs, the review subagents, pushing this branch and opening its PR.

## Out of scope

- Collapse Chain and the rows' look under Earned By (they keep the account's completion as today).
- The search's other habits: it writes `Name` onto the achievement object, and builds its criteria cache once per session.
- Lint rules for taint patterns and the other test gaps of row 56 (Calendar, Pop Out, Reward preview, Collections, skin plugins, the stubs of the whole-addon boot): the backlog's later items.
- A release.