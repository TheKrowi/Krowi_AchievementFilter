# Brief: Today's window behind the same rules as any later window
Asked by Krowi (maintainer). Source: step 7 of [docs/work/2026-12-25-facts-progress-results](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/work/2026-12-25-facts-progress-results/plan.md) ([PR 561](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/561)), "State belongs to its window".
Status: signed (agent, 2026-12-27)

All five steps are built now, in order. The modern window itself gets a brief of its own.

## What you want and why
A later, modern window should be able to stand next to today's window, over the same achievements, without the two getting in each other's way. The steps before this one did that for the data: counts are kept in one place, a change is announced once, and progress has one writer. What the window has open is still spread over three places that every window would share:

- **On the tab buttons:** the selected category and achievement, and how much higher the selected row is.
- **On the data itself:** which categories are folded open (`NotHidden`, `NotCollapsed` on each category). Two windows could never show a different tree.
- **In the files:** the shown list, the row under the mouse, the Summary's bars. There is one of each per file, however many windows use the file.

And the parts of the window call each other by their global name, on 54 lines of `Gui/` and `Api/API.lua` (read from `main` at `4bc7c3fd`; 37 name the three lists or the objectives, 17 the search and the filter button), so a second category list would open its category in the first window.

Wanted: today's window follows the same rules as any later one.

| Rule | What it means |
|---|---|
| 1. A window owns what it has open | tab, category, achievement, folded tree, shown list: one table per window |
| 2. A window never writes on an achievement or category | with two exceptions: the highlighted row, which is step 8, and the mark that shows one filtered-out achievement during a selection. A field kept only for a known outside addon would be a third (*Decisions*) |
| 3. A window listens | it follows the one change signal (`Data/Changes.lua`) and asks at its next show what it missed. Done already |
| 4. Parts find each other through their window | never by the global name of one of the window's own parts. Blizzard's frames it hangs on keep their names |
| 5. Asking a window to show something goes to that window | the public `KrowiAF_*` functions mean today's window |

### What it gains
- **Players: nothing to see,** apart from one small fault that goes away (step 1). This is the preparation for the modern window, which Krowi decided on (*The modern window*).
- **It is a real condition for a second window,** not a nicety: without steps 2 and 3 the two windows change each other's selection and tree.
- **For the code:** folding a category no longer writes on the data, and a test can open two windows side by side and compare them.
- **A fault of this kind exists today.** The Summary's list and the calendar's list use the same code, and its "never show the border" switch is one per file. Once the calendar's list is made, the Summary's list no longer gets its border back after it was empty. Read from the code, not yet seen in the game.

## Done when
1. **Two windows, two states.** Two model windows over the same categories have a different tab, category, achievement, folded tree and shown list; opening, selecting and folding in one changes nothing of what the other has open. A jump through a public function (*Go to*, a chat link, a toast) acts on today's window by design, wherever it was clicked. What the windows share still changes in both: filters, the player's lists, counts and the one *Search Results* category. The highlighted row is left out (step 8). Evidence: a headless scenario per kind of state, red before its step; the objectives in game (*Decisions*).
2. **Both follow a change.** After each kind of change on the signal, both windows draw the new state, whichever is drawn first; a category that is gone or filtered away, and an achievement the filters reject, is let go in each window that had it selected, at that window's next draw; a category on a tab that is not open, when that tab is next drawn. Filtered away and back before that draw: it stays selected. How a category is folded is not touched by filtering, before or after a draw. Removed and made again is a new category: not selected, and folded. Evidence: the `window` suite, each scenario with two windows.
3. **Same results.** What today's window draws is equal before and after every step: `results-file.lua` on the old and the new build, on both clients, without a difference. The border of *Done when* 8 is the one intended change; it is not in that file. Evidence: its `-compare`.
4. **Same behaviour.** Selecting from a click, a toast, the right-click menu, the browsing history, the world map button, a search hit, a chat link and the Summary ends at the same tab, category, row and tree as before. A tab comes back to the category and achievement it had, unless a draw let go of it in between or the data was loaded again (*Decisions*). Evidence: the `earned`, `navigation`, `merged`, `worldmap`, `menu`, `features` and `window` suites, headless and in game on Retail and Mists; scenarios added first for the paths no suite has.
5. **No slower.** The eleven actions in the table of the parent plan (*Steps 1 to 5: the times before and after*) are no slower than before beyond the spread of the old build's own runs, builds measured in turns, in game on Retail and Mists. Each step is compared with the build before it, and the last one built, whichever that is, also with the build before step 0, so small losses cannot add up. *(Limit changed on 28 December 2026, after the first numbers were read: no action more than 2 ms or 10% slower, whichever is larger, and nothing that grows with the number of achievements or repeats every frame; the reason and the numbers are in the plan, Proof.)* Rows validated are equal. Evidence: the `window` suite's numbers.
6. **Outside code keeps working,** as far as it calls or reads. The `KrowiAF_*` functions and frame names stay, and `addon.Gui.SelectedTab` keeps answering with today's window's tab. Evidence: the `plugins` suite and a list, per step, of who reads what moves.
7. **It stays that way.** A lint rule covers the addon's own Lua, its skins, its tests, the headless tools and scripts in its XML files included, comments and docs not. `Gui/Collections/` is left out: it is a parked experiment that never loads. The one file with the tests' helper is left out too, since it also reads the old build. It fails on `NotHidden` or `NotCollapsed`, on the selection fields outside the window's own table, and, in `Gui/` and `Api/API.lua`, on a part of the window (the category list, achievement list, Summary, objectives, search box with its previews, results and options button, filter button) called by its global name outside the one file that puts today's window together. Giving a frame its name in XML, or anchoring to it there, is no call; a script in an XML file is. A line kept for a known outside addon is listed with its reason. Evidence: the rule fails on a planted line of each.
8. **The border comes back.** The Summary's list has its border again after it was empty, also once the calendar has been opened, and the calendar's list still has none. Evidence: a scenario, red first.
9. **Nothing saved changes.** Nothing in the saved files is added, moved or read in another way. (The scroll place of *Decisions* is a field on a tab button and was never saved.) Evidence: `git diff`, and the settings of both games compared before and after the in-game runs.

## The small steps
Each step is one pull request that can ship on its own. After any of them the work can stop without leaving a half: *Done when* 3 to 6 and 9 hold after every step, 8 from step 1, and 1, 2 and 7 for what the steps so far moved. The rest is then not done, not failed.

| Step | What | Size and risk |
|---|---|---|
| 0. Safety net | Scenarios with two model windows, headless only, recorded as open where today fails | small; only offline tools |
| 1. File locals onto their frame | The shown list, the row under the mouse, the names of merged categories, the Summary's bars and counters, the small list's two switches, the results frame's last search, the width the objectives were last laid out for | small; fixes the border |
| 2. One table per window for the selection | First the 13 tests and offline tools that read or set the selection by name go through one helper of the tests, which works on the old and the new build. Then tab, and per tab the category, achievement and the row's extra height. Filters are asked with the category, no longer "whatever tab is open" | middle; every way to select something passes here |
| 3. The folded tree off the data | The 2 tests that read it by name first go through the helper. The window remembers what is folded open; whether a category shows follows from its parents | the highest; the most visible part, and one skin reads it |
| 4. Parts ask their window | The 54 lines that call by name go; a row, a category button and the Summary's bars act on the window they are in; the public functions pass on to today's window | middle; many small edits, no new behaviour |

The lint rule of *Done when* 7 grows with steps 2, 3 and 4, each adding what it moved.

**When they merge:** a step that changes a file that ships, tests included (`Tests/` is in the zip and the release gate counts only runs newer than it), merges after its game test and not while 109.1 waits for Krowi's answer. Offline tools (`.claude/`) and docs can merge before that.

## Decisions
**The modern window**, as decided by Krowi (passed on 27 December 2026):
- It is a window of its own, outside the core. Today's window and the modern one both stay for good, both can be open at once, and switching between them is easy.
- Retail first, with Guild, Statistics and Compare from the start.
- *Our advice, not a decision:* its own window in the style of Blizzard's Collections window.

Decided by the session:

- **Where today's window keeps its state:** on a table of the addon, never on `AchievementFrame` or another Blizzard frame.
- **State is kept per window and per tab name,** not on the tab button. A modern window may have no tab buttons. Today's buttons stay what the player clicks.
- **Each window has its own shown list; the counts stay shared.** Both follow the same filters, as the parent brief decided. The achievement list is short work to make, and a list depends on the category that window has open.
- **What each window keeps of its search** (left to this brief by the parent): the text, the hits and the results frame belong to the window. The special category *Search Results* stays one for the addon, filled by the last search shown as a category. A second window with a search of its own needs an answer for that first, in the modern window's brief.
- **The criteria texts the search reads stay shared:** they come from the game and are the same for every window. So does the mark that the latest achievements were read this session, since the list it guards is saved once per character.
- **A category shown although the filters hide it.** `Api/API.lua` sets `AlwaysVisible` on the categories of the path and takes it off again within the same call, and on the achievement likewise. No other window draws in between, because a change that redraws at once is never fired there. The category part moves to the window in step 3, as "shown for this selection", with the same life as today: from the call's start to its end, so the next redraw hides the category again. The achievement's stays: the filters read it, and it is off again before the call ends. `AlwaysVisible` as the player's setting for the special categories stays on the category; it is the same for every window.
- **What a window does when its selection goes** is what it does today: a category that is no longer listed (filtered, removed or merged into another) gives way to the first one listed, and a filtered-out achievement leaves nothing selected. A redraw checks the selected achievement on every tab of the window, not only the open one. With no category listed at all no category is selected (the achievement stays by its own rule, below), and the first one is once there is one again. The selected achievement is let go only when the filters reject it: not when its category gives way, and not when it left the category. All read from `CategoriesFrameMixin:Update` and `AchievementsFrameMixin:ForceUpdate`.
- **A tab that is hidden in the options** changes nothing for a window that is on it, as today: only its button goes (`gui:ShowHideTabs`).
- **A new search shown as a category** reaches another window that has *Search Results* open at that window's next draw.
- **Asking filters with the category** gives today's window the same answer as now, since a list only ever asks for the category it shows.
- **The objectives under the selected row** are one frame for the whole addon (`KrowiAF_AchievementsObjectives`), moved under whichever row is selected. Two windows with a selected row each need one each. In step 4 the row asks its window for it; today's window answers with the frame that has the name now. The headless model does not draw rows, so this one is proven in game, by the `window` suite with a second list on a frame of the test's own.
- **The scroll place is not part of this.** The category list reads a saved scroll place (`CategoryScrollPercentage`) that nothing writes, so today a tab does not come back to where it was scrolled. It is a field on the tab button, in no saved file. That dead read goes in step 2. Remembering the place would be new behaviour and its own item.
- **The browsing history follows today's window only,** since its arrows are on it. The slot that tells it about a selection passes the window's state instead of the tab button; the feature reads the same two names from it.
- **After the data loaded, or loaded again,** every window starts its open tab over at the first category, whatever was selected there, as today (`StartOver`), a closed one at its next show. Its other tabs are not cleared: a category of the old data is no longer listed, so each gives way to the first one when that tab is drawn. A selected achievement is not cleared by this, only by the rule above, as today. Which tab a window opens on is as now for today's window, and for a later one a matter of its own brief; the folded tree of the old categories is dropped, not kept.
- **A window that is closed keeps its state** for the session, as today. Nothing of it is saved between sessions.
- **A category that is merged into another and out again** is the same category, so its folding is kept, as with filtering.
- **The build before step 0,** for the timing, is commit `62e14249`. When other work has merged since, the comparison is between that commit with the other work and without these steps.
- **The GW2_UI skin** reads `NotCollapsed` from the category to turn its arrow. It ships with the addon, so in step 3 it asks the window of the button instead: one line. The parent brief kept the skins unchanged; this is the one exception, because keeping the field would keep the write on the data.
- **Outside addons are checked before each step.** They can reach the categories through `KrowiAF_Categories` and the tab buttons by their frame name. If a known one reads a field that moves, today's window keeps that field in step with its state, and the lint rule lists that one line. That is for reading. A field written from outside has no effect any more; an outside addon that does write one is a reason to stop and ask before the step.
- **Left for the plan of the step it belongs to:** a jump into a closed window right after a reload (step 2), an error in the middle of a selection (step 3), two windows with a different search (when a second window gets one), how often each timing is run, and which outside addons are looked at.
- **How the window opens is not touched.** The replaced Blizzard functions, the tab row, opening in combat, Escape and the frame's size and place stay exactly as they are. That is the [rebuild plan](https://claude.ai/artifact/CeUrvtctAgvHJmQJvZM11P)'s own question.

Brief check: 2026-12-27, Sonnet, 70 cases, 10 conflicts, 9 gaps: all settled in the text above. The largest were what two windows still share, when a selection is let go in a closed window, how long a filtered-out category stays shown, which build a step is timed against, and which files the lint rule covers. Run again on the revised text: 70 cases, 4 conflicts, 11 gaps, all settled above; most asked what a window does today when its selection goes, which is now written down. A third run after those answers were held against the code (one was wrong): 82 cases, 3 conflicts, 13 gaps, settled above or left to a step's plan. A fourth run, after Krowi's choices for the modern window were written in: 76 cases, 7 conflicts, 4 gaps, all settled above.

## What the modern window on Retail then still needs
Its own brief settles these. "Outside the core" means a feature with its own switch, which reaches the core only through `Slots.lua` and never the other way round.

| Needed | Where it stands |
|---|---|
| **The highlighted row (step 8 of the parent plan)** | Needed first, since both windows can be open at once. Today's list lets Blizzard write `selected` on the achievement. A list that keeps its own selection still reads that mark (`ScrollUtil.lua:395`), so it would highlight what is selected in the other window. It needs a look in the game |
| **The combat test** | I found no record that it was run. It decides whether a window can open in combat without replacing Blizzard's functions. A frame of our own is expected to be the easier case, but that is not proven either |
| **Guild, Statistics and Compare** | Today these are Blizzard's own tabs and frames; the addon has no list of its own for them. What the modern window can show itself, and what needs Blizzard's frames, is to be found out |
| **A look** | New: the frame, the rows and the category buttons. Krowi judges it in the game first |
| **How it opens, closes and switches** | A key, a button or the minimap icon, Escape, a remembered place, and the way from one window to the other |
| **Which window answers** | The public functions mean today's window. Which window a chat link, a toast or *Go to* opens becomes a slot, so that the core does not name the feature |
| **A search of its own** | It needs an answer for the one *Search Results* category (*Decisions*) |
| **Texts** | The switch, its description and its help page in all 11 languages |
| **Skins** | ElvUI, GW2_UI and EllesmereUI do not know it; it shows unskinned at first |

## Rollout
1. This brief, docs only.
2. Steps 0 to 4 in order, each a pull request on the one before it, with its suites on Retail and Mists before it merges; step 0 has nothing that runs in the game and needs none. Each can ship in a normal release.
3. The modern window gets a brief of its own.

## Undo
Revert a step's merge commit, newest first. Nothing saved has to be converted back.

## Areas of concern
- Data leaving the machine, money, anything irreversible: none.
- Live devices: the in-game runs of each step, on an idle PC by the workspace's rule.
- **Selecting something is the busiest path in the addon.** Toasts, menu, history, world map, search, chat links and the Summary all end there. That is why the paths get their scenarios before step 2.
- **The order of drawing.** Selecting a category makes the list, counts and scrolls in a fixed order, and a merge of small categories can change which category is meant. The steps keep the order; a change of it is its own commit.
- **The tree is rebuilt under the window.** Watch List, Excluded and Tracking add and remove categories while it is open. State kept by category must not keep one in memory that is gone, also in a closed window (weak keys): a `memory` scenario adds and removes one a hundred times.
- Taint and secret values: only the addon's own frames and tables; no new hook, and the existing one on `AchievementFrame_ForceUpdate` stays. The taint review reads steps 1 to 4.
- Combat's script time limit: the earn still counts nothing; `earned` holds it.
- Retail and Classic: the same code on both; both are run.
- Saved variables and migrations: none.
- Every locale and player-facing text: none, apart from one changelog line for the border.
- Plugins and skins: one line in the GW2_UI skin, step 3.
- Background jobs that allocate: none new. Drawing the tree makes no more tables than now.

### Rules nothing enforces
- "A window never writes on the data" is held by a lint rule on the known names (the window's own functions, `addon.Gui.SelectedTab` and what a slot is handed are the allowed ways to ask; names in XML attributes count as calls by name); a new field with another name is for the review to see.
- That nothing redraws another window while a selection is under way: a scenario holds it for the paths of today.

## Needs you
Nothing for these steps.

## Out of scope
- The modern window itself: its frame, its look and what it shows.
- Replacing the way the window opens, and the replaced Blizzard functions.
- Filters or counts of its own per window.
- The unfinished Collections window (`Gui/Collections/`). Its files are not loaded, whatever the hidden setting says; it is not kept in step, and whoever picks it up starts from the new rules.
- Remembering the scroll place, and reopening after a login where the player left off.
- `ScrollToNearest` never finding its row ([docs/backlog.md](../../backlog.md), "From the merged category headers"): its own fix, since it changes what a click does.