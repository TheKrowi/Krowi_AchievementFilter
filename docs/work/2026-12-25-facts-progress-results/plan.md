# Plan: Facts, progress and results kept apart, and one change signal
Brief: [brief.md](brief.md). Status: accepted

Read from the code of `main` at 24e8310a (2026-12-25). Line numbers are of that commit.

## Who writes and reads what today

### Facts
| What | Written by | Read by |
|---|---|---|
| `Achievement`: `Id`, `Faction`, `OtherFactionAchievementId`, `RewardType`, `IsPvP`, `IsRealmFirst`, `BuildVersion`, `TemporaryObtainable`, `Previous/NextAchievements`, `Guide`, `TransmogSetIds` | the data load (`Api/AchievementDataApi.lua`) and the features' data fields | filters, rows, tooltips, menus |
| `Achievement`: `Uncategorized`, `IsTracking`, `DoesNotExist` | the login cache walk (`Data/AchievementCache.lua:25,32,113`), from the game's data | filters 13, 15, 16; search |
| `Achievement.Category`, `MoreCategories` | the category build; **also** the special categories (Tracking, Uncategorized, Time Limited, Recently Added) through `Category:AddAchievement`, and `UnlinkTrackingCategories` (`Data/SpecialCategoryAchievements.lua:118-137`) | selecting, other locations, the recount after an earn |
| `Category`: `Id`, `Name`, `Parent`, `Children`, `Level`, `CanMerge`, `IgnoreFilters`, `TabName`, `Tooltip`, `Achievements` | the category build; **also** `Name` and `Achievements` of Current Zone (`Data/Data.lua:126`), Selected Zone (`Features/WorldMapButton/ButtonMixin.lua:32-33`) and Search Results (`Search/PreviewContainer/PreviewContainerMixin.lua:8-9`), and the trees of Watch List, Excluded and Tracking | everything |

The special categories are lists of results in the shape of a fact. They stay that way; what changes is that a refill fires the signal.

### Progress
| What | Written by | Read by |
|---|---|---|
| Earned | the game (`GetAchievementInfo`); a copy per character in `KrowiAF_Achievements` through its owner | filters 1, 2 and 11, counts, rows; the copy: tooltips, Data Manager, calendar, Summary |
| Tracked | the game (`IsTrackedAchievement`) | rows |
| `IsWatched` | `SavedVariables/Achievements.lua:299,309` (from `achievement:Watch`, `ClearWatch` and the load) | row icon, the row's modifier click, right-click menu |
| `IsExcluded` | `Objects/Achievement.lua:138,143` | filter 12, search, row icon, modifier click, menu |
| `WatchListCategories`, `ExcludedCategories` (where the list shows it) | `Data/SpecialCategoryAchievements.lua` | removing it again, the recount after an earn |
| `IsTracked` (copy) | the row draw (`AchievementButtonMixin.lua:185,187`), the earn (`AchievementCache.lua:272`) | one reader: `ToggleTracking` (`:650`) |
| `IsCompleted`, `IsAccountWide` (copies, `IsCompleted` by the Earned By look) | the row draw (`:452,464,473,528`) | four tooltip parts, the row's warband icon; empty until a row was drawn |

### Results
| What | Written by | Read by |
|---|---|---|
| `Category.NumOfAch`, `NumOfCompAch`, `NumOfNotObtAch`, `NumOfFutureAch`, `ShowCollapseIcon`, `Merged`, `MergedAchievements`, `MergedCategories` | `Category:GetAchievementNumbers`, called from the category list, the Summary, `Api/API.lua`, `Data/SpecialCategories.lua` and the Collections window | the category list and buttons, Summary, achievement list, `GetMergedCategory` |
| the shown list (`cachedCategory`, `cachedElements`) | file locals of `AchievementsFrameMixin.lua` | the same file |
| `RequiredForIds`, `PartOfAChainIDs` | `Objects/Achievement.lua`; the second has no caller left | tooltip, menu |
| search hits | the search box, fresh per keystroke; `Achievement.Name` left behind for the sort | the previews; Search Results |

Which filters a count uses comes from `Filters:GetFilters(category)`, which answers with the **selected tab's** filters whatever tab the category is from. Counts of another tab are right today only because every such count is followed by a recount when that tab is drawn.

### The "refresh later" marks
| Mark | Set by | Read and cleared by | With a second window |
|---|---|---|---|
| `category.CountsDirty` | an earn (`AchievementCache.lua:273,279`), zone (`Data.lua:127`), Time Limited (`SpecialCategories.lua:136`), Tracking and Uncategorized (`SpecialCategoryAchievements.lua:198,212`), Selected Zone (`ButtonMixin.lua:34`), search (`PreviewContainerMixin.lua:10`), watch and exclude (`Category.lua:94-125`, on the leaf, where nothing reads it) | category list (`CategoriesFrameMixin.lua:84-91`), `Api/API.lua:97-99` | first reader clears it. The counts are shared, so they are right, but the second window is not told to redraw |
| recount per tab (`Filters.MarkRecount`, `TakeRecount`) | `Gui.lua:446`, `FilterButtonMixin.lua:75,83,127`, `Filters.lua:138`, `Data.lua:44` | category list `:120`, Collections `:75` | same |
| `AchievementEarnedUpdateSummaryFrameOnNextShow`, `...AchievementsFrameOnNextShow` | an earn (`AchievementCache.lua:268-269`) | Summary `:102`, achievement list `:138` | the second window shows an old list |
| `updateOnNextShow` | achievement list `:297` | achievement list `:138,306` | one per file, shared by all windows |
| `updateAchievementsOnNextShow` | `Gui.lua:450,458`, `Options/Layout.lua:406,446`, guides and reward preview options | Summary `:352`; **never cleared** | works, by redrawing always |
| `RefreshOnNextShow` | objectives frame, on `CRITERIA_UPDATE` | the same frame, on show | fine: one per frame |
| `addon.SearchOptions.Changed` | search options, `Filters.lua:140` | search box `:307`; never cleared | fine; left as it is |

### Who tells the windows
- **The earn, four times:** the core (`Krowi_AchievementFilter.lua:127`) and the three frames, each with its own event and one-second timer. The Summary calls the category list to get fresh counts.
- **By name:** `KrowiAF_CategoriesFrame:Update(true)` with `KrowiAF_AchievementsFrame:ForceUpdate()` in `Data/SpecialCategories.lua:75`, `Data/SpecialCategoryAchievements.lua:202,216`, `Options/Layout.lua:48,75,176,197,397,407`, `FilterButtonMixin.lua:90,132`, `FilterButtonRewardTypes.lua`, and the options of two features.
- **Through `Gui:RefreshView`** (every tab recounts): `Data/SpecialCategories.lua:139` and five places in `Data/SpecialCategoryAchievements.lua`.
- **Not on an event at all:** the zone, looked up whenever the category list draws or the achievement list is forced.

### Window state on shared objects
| What | Where it is | Read by |
|---|---|---|
| selected tab | `addon.Gui.SelectedTab` | about 25 places: the three frames, rows, filters, options, two features, the GW2_UI skin |
| selected category and achievement, scroll place, `Extend` | the tab button | the same |
| `NotHidden`, `NotCollapsed` | the category object | category list, category button, GW2_UI |
| `AlwaysVisible` | category and achievement, set for one selection (`Api/API.lua:23,57,115,125`) and by a setting | category list, filters, counts |
| highlighted row (`achievement.selected`) | the achievement, by Blizzard's intrusive selection | achievement list |
| `highlightedButton`, the Summary's `categories`, `statusBars`, `lastShown`, `buildAtLeastOnce` | file locals | the same file |

## Order of work
Each step is one pull request. The step's suites are named as "Runs", the suites on top of what `Get-AffectedSuites.ps1` picks, headless and in game on Retail and Mists.

**Step 0. A safety net.** No addon code.
- A results fixture, a script of its own next to `bench-playtime.lua` (which needs a player's saved file and is Retail only): the whole addon on the real data of both clients, with what is earned, the season and the date fixed by rule. The same script runs against the old and the new checkout and drives only names that stay (`GetAchievementNumbers`, the frames' `Update`, `addon.Gui.SelectedTab`). Every tab, and Current Zone, Selected Zone, Tracking and the Watch List, gets **filters of its own that differ from the others**; with the same filters everywhere a count under the wrong tab would look right. It has two parts:
  - *drawn*: each tab selected and drawn as the window does, the category list, its four numbers, the merges, the list of a set of categories, a few searches, and sequences (change something under one tab, then draw another). This part stays equal through steps 1 to 5.
  - *raw*: the counts of a tab with another one selected and with none. This part changes at step 1 on purpose; the expected change is written down first.
  - The file is written fresh each time and not kept in the repo, since a data patch would change it.
- The numbers that are missing: Mists, opening the window cold and warm, exclude, folding a category open, a filter click.
- Scenarios with two readers, written as open against their target where today fails.
- `Tests/Earned.lua`, `Tests/Filters.lua` and `run-tests.lua` read the marks by name in some places. They change to outcomes (which categories were recounted, how many rows) while the marks still exist, so the later steps do not edit their own proof.
- *Gain:* every later step can be proved. *Risk:* none for players. *Proof:* two runs of the same build are byte-equal; a planted wrong count is caught.

**Step 1. One place that counts.** `CountsDirty` and the recount per tab become revisions, in one new file that also holds the counting now in `Objects/Category.lua` and `Globals.lua`. The filters come from the category, not from the selected tab: the ones of the tab it belongs to, or its own for Current Zone, Selected Zone, Tracking and Watch List. The revision is kept per filter table, so a change of the Current Zone filters recounts only that list.
- *Gain:* one rule for "is this count still right", and a count no longer depends on which tab is open. *Risk:* a missed change leaves an old number. The two-reader scenarios and `earned` cover each source in the table above. *Proof:* results fixture equal, the same recounted categories per scenario, rows validated not higher. *Runs:* earned, merged, filters, special, progress.

**Step 2. The signal, with the earn first.** `addon.Changes` with one kind. The three frames drop their own event and the two earn flags; the wait of one second is in one place.
- *Gain:* one path instead of four for the event that caused the combat error. *Risk:* order: counts must be fresh before the Summary draws. *Proof:* `earned` before and after, rows and milliseconds, none during the event; `memory`. *Runs:* earned, memory, progress.

**Step 3. Filters on the signal.** One function writes a filter and fires. The tab buttons read their tab's filters when used, which fixes the profile switch (row 60, S-015) in a commit of its own.
- *Gain:* the filter menu no longer has to know three frames. *Risk:* a write on the all-tabs filters reaches every tab; the `filters` suite has it. *Proof:* results fixture with the filter sets switched live; `filters` `sort-pick-keeps-recount`, `saved-flags`; a new scenario for the profile switch. *Runs:* filters, options, merged.

**Step 4. Lists on the signal.** Watch List, Excluded, tracking, Uncategorized, Current and Selected Zone, Search Results, Time Limited and the end of the load fire *lists* or *loaded*. Data code stops calling frames. The zone lookup keeps its place, at the draw. Then, as its own commit: watching or excluding recounts only the achievement's categories and the special ones.
- *Gain:* the data layer no longer knows the window, and one click no longer recounts five tabs. *Risk:* the highest of the first five: many callers, the first seconds of the load, and the order of redraw and saved write. One list type per commit. *Proof:* `special` and `tracking` before and after, results fixture after each kind of list change, the rows validated by one exclude. *Runs:* special, tracking, earned, menu, worldmap, features.

**Step 5. Looks on the signal.** The options that only change a row fire *looks*. `updateOnNextShow` and `updateAchievementsOnNextShow` go; each window compares revisions. The lint rule for the dropped names and for refresh calls by name comes in.
- *Gain:* a new row option is one line, and the old way cannot come back. *Risk:* small: a row that keeps its old look. *Proof:* a scenario per option group that the row was drawn again, also after opening a closed window; the lint rule fails on a planted call. *Runs:* options, features, pictures.

**Step 6. Progress has one writer.** Built on 27 December 2026: [2026-12-27-progress-one-writer](../2026-12-27-progress-one-writer/plan.md). The row draw stops writing on the achievement; `ToggleTracking` and the tooltips ask the game. The unused `GetPartOfAChainIDs` goes. A lint rule names the one writer of `IsWatched` and `IsExcluded`.
- *Gain:* a tooltip no longer depends on what was drawn before. *Risk:* `IsCompleted` follows Earned By, not the game's plain answer, so the tooltips need the same rule. *Proof:* tooltip lines per Earned By choice, for a drawn and an undrawn achievement; tracking on and off. *Runs:* tooltip, tracking.

**Step 7. State belongs to its window.** Built on 28 December 2026: [2026-12-27-window-same-rules](../2026-12-27-window-same-rules/plan.md); the scroll place was left out there. With the window part of the rebuild (brief, *Decisions*). First the file locals move onto their frame. Then selected tab, category and achievement, scroll place and what is folded open move into one table per window; `addon.Gui.SelectedTab` stays as the main window's answer for the skins.
- *Gain:* the real preparation for a second window, and folding code that no longer writes on the data. *Risk:* selecting from a toast, the menu, the history and the world map all pass here; the GW2_UI skin reads the folded state. *Proof:* `earned` `expand-path-state`, `navigation`, `merged` in game with its screenshots, two model windows headless; time of folding a category open, before and after. *Runs:* earned, navigation, merged, plugins, features.

**Step 8. The highlighted row per window.** Likely not needed: the [brief of the modern window](../2026-12-28-modern-window/brief.md) gives its list rows of their own, which the mark does not reach. Only with a second window. Blizzard's intrusive selection writes `selected` on the achievement, so two windows would share the highlight.
- *Gain:* none before there is a second window. *Risk:* visible: row height, scrolling and selecting are tied to it; needs a look in the game first. *Proof:* to be written then.

**Step 9. The data load.** Its brief: [2026-12-27-data-load](../2026-12-27-data-load/brief.md), written after step 5 with the measurements of 27 December 2026. Parts 1 and 2 are built (27 December 2026), 3 and 4 are not: its [plan](../2026-12-27-data-load/plan.md) says why.

It includes [#569](https://github.com/TheKrowi/Krowi_AchievementFilter/issues/569): `Data/AchievementCache.lua` reads the criteria of each achievement that is not earned twice. Measured on Retail with 108.2, the second read costs about 2 ms, once per login, for 1,308 achievements. Small, so it goes in with the walk and not on its own.

*Where the time goes after login*, the biggest first. Work done by the addon on Retail after a `/reload`, measured on 2026-12-07, before the saved data was reshaped (`docs/backlog.md`, the load-time benchmark): 416-494 ms in all. Mists was not measured.

| Part | Then | What it could save |
|---|---|---|
| The walk over all achievement ids (`Data/AchievementCache.lua`) | 250-266 ms | Measured on 27 December 2026: the ids without an answer cost about 33 ms on Retail and 41 ms on Mists, and skipping them is the only part that could lose an achievement, so the walk keeps asking. It asks the game for every id from 1 to 20,000 past the highest one: about 84,500 ids for about 11,700 achievements on Retail, so about 86 % of the questions have no answer. The criteria once (#569): about 2 ms |
| The step after the walk (`FinishCacheBuild`: the special lists, their counts, the recount) | 75-82 ms in one frame, 175 ms with 395 addons | Little work, but a long hitch: it is outside the budget. Split, no frame needs more than its budget. Recently Added and Time Limited each go through every achievement; one pass can serve both |
| Achievement data | 55-66 ms | About 10 ms, the duplicate-id message ([#570](https://github.com/TheKrowi/Krowi_AchievementFilter/issues/570)), its own fix |
| End-of-load tasks, by the code mainly the Achievements tab from the game's own categories | 38-45 ms | Not known; it asks the game for the previous achievement and the category of every achievement |
| Zone data | 27-30 ms | No work saved, only moved, if it is made when a zone is first asked for |
| Category data | 19-23 ms | Nothing worth it: every tab needs it |
| Tooltip data | 6-7 ms | No work saved, only moved, if it is made at the first tooltip |

Before login, on the loading screen: the addon's files 166-182 ms, its saved file 67-76 ms since docs/work/2026-12-07-saved-data-owners. The ideas for those are in `docs/backlog.md` and are not part of this step.

*How it is spread over frames.* Each frame gets `500 / targetFPS` ms, half a frame. Measured on Retail with 108.2 after a `/reload` ([#568](https://github.com/TheKrowi/Krowi_AchievementFilter/issues/568#issuecomment-8096816475)). Single runs, except `targetFPS` 0 (five), so small differences between rows mean little.

| Frame rate | targetFPS | Work per frame | Frames used | Spread over |
|---|---|---|---|---|
| 30 | 30 | 17 ms | 20 | 0.9 s |
| 60 | 60 | 8 ms | 32 | 1.0 s |
| 120 | 120 | 4 ms | 66 | 1.3 s |
| 30 | 60 | 8 ms | 31 | 1.2 s |
| 120 | 60 | 8 ms | 33 | 0.9 s |
| 30, 60 or 120 | 0 | 377-440 ms, once | 1 | one frame |

- With the setting equal to the frame rate, the load takes about a second at each of the three. Half a frame each would make it about 0.6 s; the game does not hold its frame rate that early.
- In the runs that spread the load, one frame still took 62-115 ms: a single step longer than the slice. By its size that is the step after the walk; the measurement did not name it.
- After a login it is slower: 5.3-5.6 s in the benchmark of 2026-12-07, most of it waiting for frames of up to a few seconds.
- The setting is not the real frame rate. At a real 120 FPS with the setting on 60, the addon takes 8 ms on top of a frame of 8.3 ms.
- The fix for #568 (`targetFPS`, then the real frame rate, then 60) is its own pull request and comes first. This step builds on it. A budget from the length of the last frames, with a lower and an upper limit, could go further: it saves no work, but uses the long frames and spares the short ones.

*Order:* split the step after the walk, about 100 ms in one frame on Retail; split the long tasks before it, of which the start of the features is the longest on Mists, 34 ms; the budget from the real frame time; #569. Making zone or tooltip data later is not advised: it saves no work, and the first use would wait for it.

*Measure first:*
- [x] Which step takes the one long frame, and the load after a login, a few runs each: on Retail the step after the walk, on Mists the start of the features before it (the brief has the table).
- [x] The walk split in two: ids the game does not know, and ids it does.
- [ ] The first table again on the build after step 5, on Retail and Mists.

*Keep open:* emptying the raw data tables after the load ([#571](https://github.com/TheKrowi/Krowi_AchievementFilter/issues/571)) is not built now, and this step does not make it harder. So no new code reads a raw table after its kind has loaded. If a kind is ever loaded later than login, `Data/DataLoader.lua` says so in its `Needed` field, so that each table can be emptied after its own load and not at one fixed moment.

- *Gain:* no long frame at the end of the load, and the data ready sooner. *Risk:* the walk finds the achievements the data files do not list; the set of ids found must be equal before and after. The *loaded* signal of step 4 still fires once, at the very end. *Proof:* equal sets of achievements, criteria list and saved records; the results fixture; frames and longest frame at three frame rates, before and after. *Runs:* loader, special, earned, progress, memory, features.

## What is worth it
| Step | Easier to build and maintain | Needed for a second window | Advice |
|---|---|---|---|
| 0 safety net | yes | yes | do |
| 1 one place that counts | much | yes | do |
| 2 earn on the signal | much | yes | do |
| 3 filters | yes, and fixes a known bug | yes | do |
| 4 lists | much | yes | do |
| 5 looks | some, and locks it in | yes | do |
| 6 progress | some | no | done |
| 7 window state | some | yes | with the window part of the rebuild |
| 8 highlighted row | no | yes | only with the window |
| 9 data load | no, but no hitch at the end of the load | no | measured; its first two parts are worth it, Krowi decides |

Left out, with the reason:
- **New tables for facts and progress.** They are the same for every window. It would touch every reader for tidiness only.
- **Counts per window.** Both windows share the filters.
- **A general event library.** Five kinds and one list of listeners are enough.
- **Search on the signal.** It keeps nothing that can go stale, apart from the criteria texts (S-017 in `docs/rebuild-suggestions.md`, its own item).
- **The Collections window.** Unfinished and hidden; `docs/codebase-analysis.md` row 61.

## Files that change
With this plan: only this folder. Per step, mainly: a new counting file and a new `Data/Changes.lua` (names to settle at the build), `Objects/Category.lua`, `Objects/Achievement.lua`, `Filters.lua`, `Globals.lua`, `Data/AchievementCache.lua`, `Data/Data.lua`, `Data/SpecialCategories.lua`, `Data/SpecialCategoryAchievements.lua`, `Gui/Gui.lua`, the three frames, the filter button, `Options/Layout.lua`, the options of two features, `Tests/`, `.claude/tools/`.

## Risks
- **An old number on screen.** The main one. Each source of change in the tables above gets its scenario before its step, and the results fixture compares the whole tree against a fresh full count.
- **The combat time limit.** The signal never counts. *Done when* 5 and 6 of the brief.
- **Behaviour that hangs on the order.** Rebuilding a list redraws between emptying and filling it. Steps keep the order and the timing; a change of either is its own commit.
- **Work on the same files.** The header style of the merged categories goes first; one step at a time after that.

## Proof
Before and after each step, from the old and the new build:
1. `Check-Repo.ps1` with 0 errors, the two snapshots unchanged.
2. The results file of step 0, equal on both clients.
3. The affected suites, headless and in game, every line that passed still passing.
4. The numbers, three runs each, same character, same day, the build of the step before against the new one. The start values, from the in-game runs of 2026-12-25 on Retail 12.1.7:

| Measure | Now |
|---|---|
| show a just earned achievement | 3,209 rows, 34.3 ms |
| the same with the Summary open | 3,209 rows, 57.8 ms |
| one achievement counted | 0.0064 ms, 102 bytes |
| headless, show a just earned achievement | 274 rows Retail, 227 Classic |
| open the window, everything to count | 10,402 rows, 103 ms Retail; 2,150 rows, 34 ms Mists |
| open the window, nothing changed | 0 rows, 34 ms Retail; 0 rows, 19 ms Mists |
| switch to another tab, nothing changed | 0 rows, 39 ms Retail; 0 rows, 21 ms Mists |
| fold a category open | 0 rows, 2.7 ms Retail; 0 rows, 1.4 ms Mists |
| a filter click | 10,402 rows, 73 ms Retail; 2,150 rows, 24 ms Mists |
| exclude or watch one achievement | 10,403 rows, 74 ms Retail; 2,150 rows, 20 ms Mists |
| an earn with the window open, all refreshes together | 3,475 rows, 21 ms Retail; 210 rows, 7 ms Mists |
| what an earn tells the closed window (not the saved record) | 0 rows, 0.0 ms on both |

The rows below the first four are the `window` suite's (`/kaftest window`, the middle of five). Headless reads per change: `results-file.lua -numbers`.
5. `Read-GameErrors.ps1` without a new line.

## Step 0, as built
- `results-file.lua` with `window-model.lua` (`.claude/tools/headless/`): 226 sections on both clients, two runs byte-equal. Planted: an earn that forgets the second place an achievement is listed in; 24 sections differ.
- The two readers are the category list and the achievement list or the Summary, each shown or hidden: the `window` suite, a scenario per kind of change and place of the window. Today's faults it records as open:
  - a filter profile switch is not followed anywhere (known, step 3);
  - Merge Small Categories recounts only the selected tab, so another tab that was counted before keeps its old numbers until something else recounts it (**new**, seen headless and in game on both clients; steps 1 and 3);
  - a Current Zone filter does the same (**new**, seen headless only: in game the Events tab showed the same with the filter on and off, so the scenario skips there);
  - the achievement list of a window drawn during the login load is not made again at its end (**new**, step 4);
  - a change made with the window closed counts right away; only an earn waits for the window.
- `updateOnNextShow` of the achievement list seems to change nothing today, which is a headless result only: without it every scenario stays equal, since a list that is hidden is made again by the tab's own draw.
- `earn-summary` can fail only headless, where the latest list is as long as the option asks; steps 2 and 5 need an in-game check of the Summary of their own.
- `Tests/Earned.lua` names the marks in its helpers only (`Earn`, `RefreshAfterEarn`, `GetPending`, `SetPending`), `Tests/Filters.lua` in three (`WaitsForRecount`, `MarkEveryTab`, `ClearEveryTab`). Still by name, each to change with the step that drops the mark: `Tests/Merged.lua` `CountsDirty` in a clean-up (step 1), `run-tests.lua` the unset earn flags of the `earned` and `isolation` environments (step 2) and a stand-in's `MarkCountsDirty` (step 1).
decided: the two-reader scenarios are a suite of their own instead of lines in `earned`, because the headless model of `earned` has no achievement list or Summary.
decided: the rewritten `earned` keeps one place that calls the earn's own function, since the game cannot earn an achievement for a test and the real event would save one.

decided: earned and window, because `Tests/Files.xml` only gains the new suite's line and no addon code changed.

## Steps 1 to 5: the times before and after
The commit on `main` right before the first step merged: `32d5b707` (the unreleased 109.1 with two small fixes, without the counting work). It is also the "before" build, since the frame budget changed there.

In the game, 26 and 27 December 2026, Retail 12.1.7 and Mists 5.5.4, same character and addons. main and the five steps ran in turns, four rounds a game, and four more of the builds with a close call; the median of a build's runs in milliseconds, each run the middle of five. Two Retail runs were made again, decided before their numbers were read, because the PC was in use while they ran.

| Action | Game | main | step 1 | step 2 | step 3 | step 4 | step 5 |
|---|---|---|---|---|---|---|---|
| open the window, everything to count | Retail | 99.45 | 98.45 | 97.45 | 97.2 | 96.55 | 94.95 |
| open the window, everything to count | Mists | 33.3 | 32.95 | 32.15 | 31.9 | 31.1 | 31.0 |
| open the window, nothing changed | Retail | 32.6 | 32.75 | 32.6 | 32.9 | 32.35 | 32.6 |
| open the window, nothing changed | Mists | 17.5 | 18.05 | 17.75 | 17.75 | 17.75 | 17.15 |
| switch to another tab, nothing changed | Retail | 37.75 | 37.5 | 37.4 | 37.7 | 37.65 | 36.45 |
| switch to another tab, nothing changed | Mists | 19.25 | 19.55 | 19.5 | 19.7 | 19.2 | 18.8 |
| fold a category open | Retail | 2.6 | 2.6 | 2.6 | 2.6 | 2.7 | 2.6 |
| fold a category open | Mists | 1.3 | 1.3 | 1.5 | 1.4 | 1.3 | 1.3 |
| a filter click | Retail | 71.15 | 57.85 | 59.2 | 53.8 | 53.85 | 53.6 |
| a filter click | Mists | 23.0 | 22.95 | 22.5 | 18.7 | 18.4 | 18.4 |
| exclude an achievement | Retail | 72.5 | 70.15 | 70.55 | 70.85 | 21.3 | 20.8 |
| exclude an achievement | Mists | 20.55 | 19.7 | 19.7 | 19.65 | 7.3 | 7.15 |
| watch an achievement | Retail | 73.25 | 71.1 | 71.5 | 71.4 | 7.6 | 7.6 |
| watch an achievement | Mists | 20.1 | 19.7 | 19.75 | 19.75 | 5.9 | 6.35 |
| an earn, the window open | Retail | 20.9 | 20.95 | 20.95 | 21.1 | 20.8 | 20.95 |
| an earn, the window open | Mists | 7.1 | 7.15 | 7.2 | 7.15 | 7.15 | 7.0 |
| what an earn tells the closed window | Retail | 0.0 | 0.1 | 0.0 | 0.1 | 0.05 | 0.1 |
| what an earn tells the closed window | Mists | 0.0 | 0.0 | 0.0 | 0.0 | 0.0 | 0.0 |
| show a just earned achievement, window closed | Retail | 33.15 | 33.6 | 33.4 | 33.3 | 33.5 | 33.5 |
| show a just earned achievement, window closed | Mists | 13.55 | 13.45 | 12.7 | 12.85 | 12.75 | 12.85 |
| the same with the Summary open | Retail | 61.5 | 61.6 | 60.2 | 60.4 | 62.95 | 60.8 |
| the same with the Summary open | Mists | 19.8 | 19.75 | 18.9 | 19.25 | 19.1 | 19.1 |

- **Step 5, which is what players get:** one action is measurably slower, what an earn tells the closed window: timed over 9000 calls 0.012 to 0.024 ms on Retail and 0.011 to 0.021 on Mists, once per earned achievement. No other action is slower on either game beyond the noise.
- **Logging in** is as fast as before. main and step 5 in turns: the whole load after a reload 572 ms against 568 on Mists (six reloads each), 1788 against 1782 on Retail (six each). Its last part on Retail took 98 ms on main and 101 in step 5, with runs that overlap. A first series of step 5 on Mists, not in turns, read the known achievements in 114 ms instead of 105; in turns that did not come back.
- **The steps in between** have small ones that step 5 no longer has: on Mists opening with nothing changed in step 1 (+0.55 ms, within main's own runs), another tab in steps 1 to 3 (+0.25 to +0.45 ms, within main's own runs; the cause is step 1's finding 8) and folding in steps 2 and 3 (+0.2 and +0.1 ms), on Retail folding in step 4 (+0.1 ms). No release holds a step in between.

## Follow-ups
None. The steps are work items of their own.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|
| Step 0: an error or a skip halfway left a test profile, a filter, a watch or an exclude on the player's own data | step 0, `Tests/Window.lua` | A test on real saved data undoes in code that also runs after an error, and deletes everything it can have made |
| Step 0: the picked achievement was kept for the session, so a second run could undo the player's own watch or exclude | step 0 | What a test takes as untouched is checked again on every run |
| Step 0: the Summary scenarios read the saved list instead of the drawn one, and the category rows the live counts | step 0, planted faults added | Read what the frame shows, not what it was made from |
| Step 0: "fold a category open" timed closing it | step 0, measured again | A measure asserts its effect |
| Step 0: `-only` skipped the change itself and reported nothing stale; `-compare` passed two builds with the same error | step 0 | A filter may choose what is written, never what runs |
| Step 0: a run went on when combat started | step 0 | A suite over many frames checks combat in each |
| Step 0: `earned` left an empty table of excluded achievements in the saved data (seen on Mists by comparing the files) | step 0, `Tests/Earned.lua` | Compare the saved files after an in-game run, not only the run's own check |