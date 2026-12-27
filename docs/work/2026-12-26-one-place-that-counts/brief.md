# Brief: One place that counts
Asked by Krowi (maintainer). Source: step 1 of docs/work/2026-12-25-facts-progress-results, whose plan orders the steps.
Status: done, signed (agent, 2026-12-26)

## What you want and why
The numbers beside the categories are counted once and kept until something changes. Today "something changed" is written down in two different ways, in about fifteen places, and the first window that reads such a mark wipes it. The count also takes the filters of the tab that happens to be open, whatever tab the category is on. So a number can stay old: with Merge Small Categories, its threshold, a Current Zone filter or a switch of the filter profile, the tabs that are not open keep their old numbers.

Wanted: one file that counts and that answers one question, "is this count still right?".

## Done when
1. **Same results.** The *drawn* sections of the results file are equal before and after on both clients, except where `plan.md` (*Expected differences*) names the change first. Evidence: `results-file.lua -compare`.
2. **No old numbers.** The *stale* sections of the results file say `none` everywhere; before, eight sequences did not. Evidence: the same file, and `window` `filter-merge-other`, `filter-zone-other`, `profile-*`.
3. **A count does not depend on the open tab.** The *raw* sections, made with no tab and with another tab selected, equal the tree a drawn tab shows. Evidence: the results file.
4. **An earn recounts what it did before**, and nothing during the event. Evidence: `earned`, unchanged in what it records.
5. **No slower.** Per change the number of achievements read is not higher, apart from the changes that were not followed before; the times in game are not above the spread of three runs of the old build, same character, same day, Retail and Mists. A change that was not followed before, on any tab, costs the recount it owes when that tab is next drawn; that is no slowdown. Evidence: `-numbers`, the `earned` and `window` observations.
6. **The open window follows a switch, copy or reset of the filter profile at once**, the list, the numbers and the Summary; a closed one shows it when it opens, and counts nothing before. Evidence: `window` `profile-*`.
7. **Nothing reads a mark any more.** `CountsDirty`, `MarkRecount`, `TakeRecount` and `WaitsForRecount` are gone from the addon and its tests, and the lint fails on them. Evidence: `Check-Repo.dropped-layers`.
8. **Outside readers keep working.** `category:GetAchievementNumbers()` still recounts whenever it is called, and `NumOfAch` and `ShowCollapseIcon` are still on the category. Evidence: Krowi_Reminders and the GW2_UI skin read only those; the suites call the first.

## Root cause
- `Filters.TakeRecount` and `CountsDirty = nil` use a mark up, and a mark reaches only the tables or categories the writer thought of: `FilterButtonMixin:SetSelected` returns before marking anything for a key without `checkTabs` (Merge Small Categories), and marks the Current Zone table, which no reader asks for.
- `Filters:GetFilters` answers with `addon.Gui.SelectedTab.Filters`, set once when the tab button is made (`docs/codebase-analysis.md` row 60).

## Decisions
Decided by the session:
- **A revision instead of marks.** Every change takes the next number: for one top-level category, for one filter table, or for everything. A count remembers the number it was made at and the filter table it used, and is right while nothing that concerns it is newer. Nobody wipes anything, so any number of windows can ask.
- **"Everything"** is needed next to the filter tables: Earned By, Merge Small Categories, its threshold and the placeholders count for every list, and excluding an achievement can change Current Zone and Search Results, which do not link back to their achievements. Excluding and watching keep recounting everything here; step 4 narrows them.
- **One top-level category is counted with one filter table,** looked up once: everything below it is on the same tab, or belongs to the same special list. Only a whole top-level category is recounted, since a small one merges into its parent.
- **`GetAchievementNumbers()` and `Update(true)` stay plain recounts.** The tests compare against them.
- **The filter profile switch is finished here,** not in step 3 as the plan of the whole has it. The count now takes its tab's own filters, so it follows the new profile by itself; leaving the list on the old one would show two profiles in one window. It is a commit of its own, with its scenarios and a changelog line. The tab buttons no longer keep a copy of their filters.
- **Who asks gets a right count; who only reads may not.** An outside addon that reads `NumOfAch` without the window drawing first reads the last count, as today.
- **A count is remembered at the revision it started from,** and only once it finished: a change while it runs, or an error, makes it count again. `GetAchievementNumbers()` on a top-level category is remembered like any other count; nothing in the addon calls it on a lower one.
- **Zone, tracking and search lists** report a change of what they hold for their own top-level category, one per tab that has the list, as they did; a change of their filter goes by their filter table. An earn marks every one of those lists, as it did, since they do not link back to their achievements.
- **With no tab open a special list** uses its own filters all the same; every tab's copy of a list then counts alike.
- **A selected category the new filters hide** goes as it does after a filter click: the first one shown is selected.
- **The hidden Collections window** only follows the renamed functions.

- **A profile switch, copy or reset sets the faction filters** to the character's own faction while Reset Faction Filters is on (its default), as the window's load always did: a new profile holds the defaults, which show neither faction. With it off the profile's own choice stays. Added at the review.

Brief check: 2026-12-26, Sonnet, 67 cases, 4 conflicts, 9 gaps: answered in Done when 5 and 6 and in the five decisions before the Collections one; the earn already marked Current Zone and Search Results before.

Differences a player could notice:
1. The numbers of tabs that are not open follow Merge Small Categories, its threshold and the Current Zone, Selected Zone and Tracking filters.
2. The open window follows a switch of the filter profile.

## Rollout
1. One pull request into `main`, after its in-game runs on Retail and Mists. Not part of 108.2 or 109.0; it ships with 109.1, and the release stays Krowi's.

## Undo
Revert the merge commit. No saved variable changes.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: no new hook, event or write on a Blizzard frame; the redraw after a profile switch is the one the filter menu already does. The taint review reads it.
- Retail, Mists and Forever: the same code; the first two are run.
- Plugins and skins: `NumOfAch`, `ShowCollapseIcon`, `KrowiAF_CategoriesFrame:Update` and `addon.Gui.SelectedTab` stay. No installed addon or Krowi repo reads `Filters` on a tab button, `KrowiAF_Categories` or the counting functions (searched 2026-12-26).
- Saved variables and migrations: none. The revisions are kept beside the filter tables, never on them: those are saved.
- Every locale: no new text.
- The data snapshots and the headless pipeline: the snapshots do not change; the headless runs load the new file.
- Background jobs that allocate: an earn writes numbers only.
- Combat's script time limit: an earn marks what it marked before, and counts nothing.

### Rules nothing enforces
- "A new setting that changes a count says so" (`addon.Counts.AllChanged`) is held by review.

## Needs you
None.

## Out of scope
- Who tells the windows to redraw, but for the profile switch: steps 2 to 5.
- Counting less after an exclude or a watch: step 4.
- Which achievement stays selected when a filter hides it.