# Brief: Facts, progress and results kept apart, and one change signal
Asked by Krowi (maintainer). Source: idea, the design step after the feature split (docs/work/2026-11-08-feature-split-poc).
Status: signed (agent, 2026-12-25)

This is the plan for all steps. No code changes with it: steps 0 to 5 are built next, each as a pull request of its own.

## What you want and why
KAF should be easier to build on and maintain, and a second window should be possible later. Two things stand in the way today:

- **One object holds everything.** An achievement or category object carries what the data files say, what the player did, what was calculated from both, and what the one window has open. Which code may write what is not written down anywhere.
- **Nobody announces a change.** Whoever changes something also has to know every window that shows it, call each one by name, and leave a "refresh later" mark for a hidden one. There are seven kinds of such marks. Several are wiped by the first window that reads them, so a second window would keep showing the old state.

Wanted: three layers with one writer each, and one signal.

| Layer | What it is | Who may write it |
|---|---|---|
| Facts | what the data files and the game's data say: category, faction, patch, reward type, series | the data load and the plugin data API |
| Progress | what the player did or chose: earned, tracked, excluded, Watch List | the game for earned and tracked; one function each for excluded and Watch List |
| Results | counts, merged small categories, the filtered list, search hits | one place, always calculated from facts, progress and the filters |
| (Window state) | selected tab, category and achievement, what is folded open, scroll place | the window it belongs to |

Players should notice nothing, apart from the differences listed under *Decisions*.

## Done when
These hold for the whole plan; `plan.md` says which step proves which part. A step closes on its own part, so stopping after step 5 leaves 8 and difference 4 undone, not failed.

1. **Same results.** Counts per category and tab, the order of the achievement list, merged categories and search hits are equal before and after every step, for the fixed filter sets of step 0, on Retail and Classic data, with the date and the earned achievements fixed in the model. This is about what a drawn window shows. A count made for a tab that is not drawn changes with step 1 (*Decisions*, a count no longer depends on the selected tab), and step 0 writes down which. Only the named differences under *Decisions* may differ. Evidence: the results comparison of step 0, the `earned`, `merged`, `filters`, `special`, `progress` and `tracking` suites, headless and in game.
2. **Same facts.** The category and data snapshots do not change in any step. Evidence: the `category-snapshot` and `data-snapshot` rules.
3. **One signal.** No file under `Data/`, `Objects/`, `Features/`, `Options/` or `SavedVariables/` calls a refresh of the achievement window's three frames (categories, achievements, summary) by name. Showing or selecting an achievement or category still may, whoever asks (a click, a chat link, an outside call), and so may reading a frame. The same holds for the files at the root and `Settings/`. Under `Gui/` the filter menu fires the signal too; the three frames still call each other. `Plugins/` is outside code and stays as it is. The marks `CountsDirty`, `updateOnNextShow`, `updateAchievementsOnNextShow`, the two `AchievementEarnedUpdate...OnNextShow` and the one-time recount mark of `Filters.lua` are gone. The seventh, `RefreshOnNextShow`, stays: it is kept per frame and works with any number of windows. Evidence: a lint rule in the style of `dropped-layers`, added with step 5.
4. **No reader uses up a change.** With two readers, one shown and one hidden, both draw the new state after each of the five kinds of change, whichever of the two reads first. Evidence: new headless scenarios.
5. **No slower.** Showing a just earned achievement validates no more rows than before and takes no longer than before, measured on the same character on the same day, the build of the step before against the new one. Mists gets its start numbers in step 0. Today on Retail 12.1.7: 3,209 rows, 34.3 ms, and 57.8 ms with the Summary open (`earned` suite, 2026-12-25). Evidence: the suite's observations before and after; "no longer" allows the spread of three runs of the old build.
6. **No recount inside the earn event.** The signal only marks; a shown window redraws one second later, as now. Selecting an achievement within that second counts then, in the click and not in the event. No kind that redraws at once is fired from the earn. Evidence: an `earned` scenario that counts validated rows during the event: none.
7. **The signal costs nothing when idle.** Firing it with no window shown allocates nothing, and one listener that raises is reported and does not stop the others. Evidence: a `memory` scenario and one in `earned`.
8. **State belongs to its window.** After step 7 two model windows can have a different tab, selected category and achievement, scroll place and folded-open tree over the same categories. The highlight of the row itself is step 8. Evidence: a headless scenario.
9. **Outside code keeps working.** `KrowiAF_*` functions and frame names, the four skins and the plugin data API stay as they are. Evidence: `plugins` and `features` suites, `git diff`.

## Decisions
Decided by the session, as the proposal:

- **Counts stay on the category object.** They depend on the tab's filters, and a second window would share those filters and the player's settings. A category belongs to one tab, so one set of counts serves both windows. A copy per window would cost memory and a second recount for nothing. If a second window ever gets filters of its own, this is the decision to reopen.
- **A number instead of a mark.** Each change raises a revision number on what it changed: a top-level category, a tab's filters, or the looks of the rows. Counts remember the revision they were made at, and each window the one it last drew. Different means redraw. Nothing has to be wiped, so any number of windows can read it.
- **The signal is small and internal** (`addon.Changes`): *earned*, *filters* (also Earned By and merging small categories), *lists* (Watch List, Excluded, the hidden tracking achievements, zone, search, Time Limited), *looks* (options that only change how something is drawn) and *loaded* (end of the login load). Whether the player tracks an achievement is not on it: a row already listens to the game for that. It raises the revision first, then tells the windows. A shown window redraws in today's order (categories, achievements, summary); a hidden one does nothing until it shows. Each kind has a revision of its own next to those of the categories and filters, so a hidden window also sees a new search, zone or filled list; *loaded* raises all of them. A window reads the revisions when it starts to draw and notes them only once it finished, so a draw that raised, or a change that came during a draw, is drawn at the next chance. A change fired from inside a listener is handled at once, inside the first.
- **Timing stays as it is.** An earn waits one second and a filter click 0.05 seconds, so a burst gives one redraw. The other kinds redraw at once, because code that selects an achievement reads the counts right after it. A window opened, or an achievement selected, within that second shows the new counts straight away. Before the login load is done everything stays as it is now, and *loaded* redraws it.
- **Progress keeps its fields** (`IsWatched`, `IsExcluded`). They already have one writing function each; moving them into new tables would touch every reader and give nothing. A lint rule guards the writer instead. The three fields a drawn row leaves behind on the achievement (`IsTracked`, `IsCompleted`, `IsAccountWide`) do go: they say what the last drawn row showed, not what is true.
- **An earn has a revision of its own** besides those of the categories, so the Summary's recent achievements follow an earned achievement that is in no category.
- **Facts do not change after the load,** as far as the code in the repo goes: data is registered before or during the login load. The plugin data API (`Api/PluginsApi.lua`) has no call that adds data; a plugin fills the public data tables, which the load reads once. Data added after that does nothing today and stays so. The signal has no kind for it.
- **The settings' own change event stays** (`addon.Settings.OnChange`). The signal is for what is not a setting; an option that changes a list or a row fires the signal from its listener.
- **Steps 0 to 5 are built now.** Step 6 is for later, step 7 goes with the window part of the rebuild, step 8 only with a second window. What each window keeps of its own list and search is settled in the brief of step 7, and what outside addons read of the three fields in step 6.
- **Outside addons are checked per step.** Before a step changes a function or table others can reach, its users are looked up (the four skins, the maintainer's own addons, known public addons) and it keeps working under its old name.
- **Rows decide, milliseconds confirm.** The merge gate for speed is the number of achievements validated, which is exact and the same on every run; the times in game confirm it. A step that makes opening the window or an earn slower is not merged.

- **Steps 0 to 6 do not wait for the rebuild.** The [rebuild plan](https://claude.ai/artifact/CeUrvtctAgvHJmQJvZM11P) reshapes how the window opens, its tabs and how something gets selected. Steps 0 to 6 are about data and refreshing and stay useful whatever window comes out of it. Step 7 is on the same ground, so it is built together with that part of the rebuild, or on its own only if a second window is wanted before.
- **A count no longer depends on the selected tab.** Today a category of another tab is counted with the selected tab's filters, and counted again when its tab is drawn. No case was found where the player sees the first number; step 0 tests that. If one turns up, it is added below as a difference.

Differences a player could notice, each its own commit with a scenario first:

1. After switching the filter profile, the open window follows the new profile at once. Today it keeps the old one until a reload (`docs/codebase-analysis.md` row 60, S-015 in `docs/rebuild-suggestions.md`). Step 3.
2. The Summary's recent achievements are redrawn only when something changed. Today, after the first change, they are redrawn at every update for the rest of the session. The content is the same. Step 5.
3. Excluding or watching an achievement recounts only the top-level categories it is in and the special lists (Watch List, Excluded and the like), not every tab. Merged small categories fall inside their top-level category. The numbers are the same. Step 4.
4. The tooltip's earned and account-wide lines no longer depend on whether the row was drawn before. Step 6.

Brief check: 2026-12-25, Sonnet, 49 cases, 3 conflicts, 24 gaps: all settled in the text above. The largest were a window opened within the second after an earn, a listener that raises, which marks stay, and what each kind of change covers. Run again on the revised text: 70 cases, 2 conflicts, 7 gaps: the conflicts settled in Done when 1 and 6, the gaps in Done when 3 and 6 and in the decisions above.

## Rollout
1. Step 0, merged before the rest; then steps 1 to 5, each as its own branch and pull request, in the order of `plan.md`. Each can ship in a normal release before the next starts.
2. The header style of the merged categories does not hold this up. When it is chosen, the step in hand is finished first and the header comes next; the start numbers are taken again after it.
3. After step 5 comes the data load (step 9 of `plan.md`). It is measured first and gets a brief of its own; this one does not cover it.

## Undo
Revert the merge commit of a step. No step changes a saved variable, so nothing has to be converted back. A later step builds on an earlier one, so they are undone newest first; steps 6 and 7 depend only on step 0 and can be undone on their own.

## Areas of concern
- Data leaving the machine, money, anything irreversible: none.
- Live devices: the in-game runs of each step, on an idle PC by the workspace's rule.
- Taint and secret values: the signal runs in the addon's own event handler and touches only the addon's own frames. No new hook. The existing hook on `AchievementFrame_ForceUpdate` stays. The taint review reads steps 2 to 5 and 7.
- Combat's script time limit: the reason for *Done when* 5 and 6 (docs/work/2026-10-25-toast-script-too-long).
- Retail and Classic: the same code on both; both are run.
- Saved variables and migrations: none change.
- Every locale and player-facing text: no new text; a changelog line for difference 1.
- Plugins and skins: they read frame names and `addon.Gui.SelectedTab` (GW2_UI); both stay readable, and `SelectedTab` always means the main window. Nothing in the repo outside the window uses the three fields that go or calls the counting function. Outside addons were not checked, and they can reach the objects through the global `KrowiAF_Categories`: so `GetAchievementNumbers` stays as a name that passes on, and steps 1 and 6 look at the known outside plugin first.
- Background jobs that allocate: one new entry, the signal, with its `memory` scenario.

### Rules nothing enforces
- "Results are only calculated in one place" is held by a lint rule on the field names, which cannot see a write through another name. The code review carries the rest.

## Needs you
None for steps 0 to 5.

## Out of scope
- The second window itself: its frames, its look and what it shows. Today's list, category and summary code also calls its sibling frames by name in about 25 places, all under `Gui/`; that is changed when there is a window to change it for.
- The unfinished Collections window behind a hidden setting: it only follows the renamed counting functions.
- A copy of facts, progress or results in new tables, and results per window.
- Saving counts between sessions, or counting spread over several frames.
- The search: it is calculated fresh at every keystroke already. A pause while typing is `docs/codebase-analysis.md` row 55.
- Time Limited going stale when an event ends (row 49), the popouts' own events and the achievement calendar's own refresh.