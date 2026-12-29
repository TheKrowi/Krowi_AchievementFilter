# Plan: The modern window's other tabs, search, filters and Compare
Brief: [brief.md](brief.md). Status: accepted

## Files that change
- Step 1, the tabs: `Features/ModernWindow/` (new `Tabs.lua`; `Window.lua`, `Frame.lua`, both lists, `Switching.lua`), `Api/TabDataApi.lua` (a tab knows the addon that registered it), `Tests/Modern.lua`, `.claude/tools/headless/modern-model.lua` and the suite's setup.
- Step 2, the filter button: what the menu holds out of `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua` into a file of the core, listed for both clients; `Features/ModernWindow/FilterButton.lua`.
- Step 6, Compare: `Features/ModernWindow/Compare.lua` (the copy, the button); a second text in the rows of `Achievements.lua` and `Statistics.lua`; `Categories.lua` and `GameTabs.lua` for the category marked during a search; seven texts in every language.
- Step 7, the player menu: `Features/ModernWindow/PlayerMenu.lua`; one text in every language.
- Step 3, the search: finding out of `Gui/WindowFrames/Search/BoxFrame/BoxFrameMixin.lua` into a file of the core without frames; `Features/ModernWindow/Search.lua`.

## Order of work
Steps 1 to 3 are built first, each a branch on the one before, because the game was not free for step 0 and none of the three rests on its answer. They merge after their game round, in order. Step 0 comes first in that round.

- decided: the look choices E (tabs) and F (search) are built on the local look branch, on top of step 3; the pull requests hold the calmest one only: tabs along the bottom edge, results in the list on the right.
- decided: the window opens on the first tab with a button, so mostly Achievements, no longer on Expansions.
- decided: when the names do not fit side by side, the widest are cut to one width and show the whole name in a tooltip; a second row of tabs would hang over the game.
- decided: a tab's place and switch in the options are found through the addon that registered it, which a tab now keeps (`addon.Tabs[name].AddonName`).
- decided: a search stays while the window is closed, where today's box empties: the window opens as it was left. An earn does not search again (Only Search Filtered on), as today; a search at every earn is too much for a fight.
- decided: coming back to a tab shows its selected category and achievement in view, not the place it was scrolled to.

- decided: Compare rests on its own copy of the answer, not on the game's comparison lasting. That drops the check of the total of points before each redraw and the window ending its comparison when another one starts.

- decided: the copy holds every achievement and statistic of the game, found by walking its ids once a session, not the achievements the addon has loaded by then: an answer during the login load would show the missing ones as not earned.
- decided: the ids are walked over the frames from the mouse on the button on, and the game is asked only once they are there, so the answer never waits for that walk in one long script.
- decided: no comparison is ever cleared for the game, also not before a second question; whether the game answers that one is for the game round.
- decided: hiding the whole interface does not end a comparison, closing the window does.
- decided: while a search's results show, no category is marked; the mark is back when the search is cleared.

- decided: the entry goes in the four menus that hold Blizzard's own (player, party, raid player, enemy player), at the end, without a divider: one made by an addon in combat gives the game's "Interface action failed because of an AddOn". At the click the unit is asked again and must still be the same player, as the menu stays open when the player walks off or the target changes.

## Risks
- **Every tab counts at its first opening:** only the tab that is opened is counted (`tab-counts-itself-only`); its time is held against today's in the game.
- **The core changes in steps 2 and 3** (the filter button's menu, the search): each move is a commit of its own, with every line of today's suites equal on both clients.
- **New data while the window is open:** the open tab starts over at its first category, as in today's window; another tab keeps what it had, and goes to its first one when that is no longer listed (`tab-loaded-again`).

## Proof
Per step: its scenarios, each proven by breaking the code; every headless suite; lint; `/code-review` and `krowi:taint-reviewer`; the suites `Get-AffectedSuites.ps1` prints in the game, on Mists too for steps 2 and 3; login time and memory with the switch off against the build before.

Results:
- 2026-12-28, step 0, Retail 12.1.7, a fresh login, `Blizzard_AchievementUI` not loaded, then loaded: **the game answers all three without it.** Guild (31 categories, 394 entries, 287 earned, the points) and the player's statistics (40 categories, 2059 entries, 1792 with a value): the same check sum before and after. Compare with a player nearby: the answer names the player at once; points, 1678 earned with their dates and the counts per category the same before and after, nothing secret. Of the other's statistics 788 had a value both times; the check sum of their values differed at each reading, which is still to be explained (step 6). The names of a guild achievement's members were asked for and answered, but empty for the one asked: to be proven in step 5.
- 2026-12-28, what step 0 changes for step 6: **a comparison may last only 0.3 seconds.** Method Raid Tools clears it that long after the game's answer unless Blizzard's window is open. So Compare copies the other's side when the answer comes: 11682 achievements and 2059 statistics took 6 ms. After a clear the total of points is 0, so it does tell that a comparison was ended.
- 2026-12-28, the same: **Blizzard's window gives a Lua error** at every such answer while it is loaded and closed on its Summary (`AchievementFrameComparison_UpdateStatusBars` gets `"summary"`), whoever started the comparison. Settled in the brief: the window copies the other's side when it arrives, and Blizzard's window is left alone.

- 2026-12-28, steps 1 to 5 together, Retail 12.1.7, `/kaftest matrix`, every suite with everything on, everything off and the modern window alone: 1459 passed, 2 failed, both `guild-members-game`, a fault in the test. No Lua error from the addon. Decided: every matrix suite, on both clients, because the shared load, the tabs' data and the menu and search moved.
- 2026-12-28, Retail: **the game needs up to 2 ms to find one statistic or achievement by its place in a category**, so the largest category of statistics (249 of its own, 2059 in all) stood the game still for 3128 ms, as Blizzard's own tab does. With the lists filling over the frames the slowest click is 10 ms.
- 2026-12-28, Retail: **the game asks its server once a login for the members who earned a guild achievement**, and has names for about one in five. A question asked before gets no answer, also after a `/reload`, so `guild-members-game` needs a fresh login.
- 2026-12-28, the final code of steps 1 to 5: Retail, the modern window's suite after a fresh login 50 passed, 0 failed; Mists 5.5.4, every suite with everything on and everything off, 0 failed; no Lua error from the addon in either.
- 2026-12-28, the combat test for the new parts, Retail, on the look branch's build, after a `/reload`, with a dummy: **everything worked in combat, nothing blocked, no error**, Blizzard's achievement window never loaded. The window's first opening 76 ms. The first opening of a tab: Guild 9, Statistics 9, Expansions 69, Events 12, Player vs. Player 10, Specials 34 ms; the second 2 to 8. A search letter by letter for two words and one through the criteria gave their results. The filter menu opens in 51 ms and prints the game's "Interface action failed because of an AddOn", as every addon's menu does in combat (the first version's plan). Not run in combat: a search with Only Search Filtered on.
- 2026-12-28, the search's time on Retail: finding 66 ms (146 the first time), in the code both windows share; drawing the results adds 3 to 12 ms.
- 2026-12-28, *Done when* 8 with the switch off, Retail: memory after a `/reload` 49.69 MB (twice) against 49.41 MB on `main` (twice), **0.28 MB more, the size of the code**, of which the scenarios are the largest part (`Tests/Modern.lua` 50 to 137 KB of text). Frames over 5 ms in a load: 53 against 51 and 53; none over 50 ms.
- 2026-12-28, a lesson for the kit: a script that runs `Start-Game.ps1` must not be stopped between the start and the moment the kit has recorded it. The client then counts as the player's own and `-Quit` refuses, rightly. Check the length of every typed command (255 characters) before the script starts.
- 2026-12-28, the last look before the merge: the whole-tree lint found four errors that `-ChangedOnly` no longer saw once they were committed: `guild-link` put its stand-ins on the game's own functions. They are in the headless model now; no addon code changed. Lesson: a branch is linted as a whole tree before its merge.

- 2026-12-28, step 6 outside the game: the modern window's suite 118 passed, 0 failed; every other suite and the whole-tree lint clean. Not yet run in the game.

- 2026-12-29, step 7 outside the game: the modern window's suite 121 passed, 0 failed; every other suite and the whole-tree lint clean. Not yet run in the game.

- 2026-12-29, steps 6 and 7 in the game, with the steps after them: [the round](../2026-12-29-modern-window-for-players/plan.md), *The round in the game*. What of the *Follow-ups* below was not tried stands there.

## Follow-ups
- Step 7, in the game, before its merge: the entry on a friendly player, a party member and yourself; in combat, and then Blizzard's own entries of the same menu (target marker, focus, whisper, inspect), nothing blocked and no such line in the chat; whether it and Blizzard's own entry are greyed for the same players.
- Step 6, in the game, before its merge, with another player as the target and other inspect addons off: `compare-game` (every date, statistic and the points against the game's own; a second question about the same player; how many statistics change between two answers, which is to explain the check sum that differed at each reading in step 0); the first comparison after a `/reload` in combat; whether the answer can come inside the question itself; the time against Blizzard's own list.

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| Step 1, code review: a Watch List option put every tab back to its first category, not only the open one | step 1, `tab-loaded-again` | "Loaded" also means one list loaded again (`Data/Changes.lua` says so); read who fires a kind before answering it |
| Step 1, code review: from today's window with no category selected, the switch lost the tab | step 1, `switch-from-todays-nothing` | try each direction of a switch with nothing selected |
| Step 1, code review: four scenarios passed with the behaviour broken (scrolling to the selected category, the first tab, no tab with a button, the counts in the rows) | step 1, each now fails when broken | a scenario starts where the wrong answer and the right one differ, so not on the first tab |
| Step 1, taint review: none. For step 3: a click on a hit must not go through `SelectAchievementFromId` (`Gui/Windows.lua`), which loads Blizzard's window | step 3 | |
| Step 2, code review: the whole filter menu was built when the window was made, not at the first click | step 2, `filter-built-at-click` | read what Blizzard's template does at `SetupMenu` and at show; the model does the same now |
| Step 2, code review: `filter-pick-reaches-both` passed without a filter button, `filter-opens` with an empty menu | step 2, each now fails when broken | a loop over a list that can be empty asserts what it walks |
| Step 2, taint review: none | | |
| Step 3, taint review: a search the game stops halfway in combat left a part of the criteria kept for the session (today's window too), and the list between two states | step 3, `search-stopped`; the criteria by reading | what a long script fills is kept only once it is whole |
| Step 3, taint review: every focus searched again once an option of the search had changed, since nothing puts that mark back | step 3, `search-follows` | a mark two windows read cannot be put back by one: each remembers what it saw |
| Step 3, taint review: a click on a result in no category (nine achievements) gave an error in the data alone; in the game each has one from Blizzard's tree | step 3, `search-no-category` | |
| Step 3, code review: the end of a search, or the switch button in the middle of one, let go of a selected achievement that the filters hide | step 3, `search-keeps-hidden` | what is let through at one moment is lost at the next redraw: try each new redraw with a hidden one selected |
| Step 3, code review: seven faults put in went unseen (the place after a second text, a change during a search or while closed, focus, Enter), and `search-not-loaded` took any text | step 3, `search-changes` and the sharper ones, each fails when broken | a state that replaces another is tried with every change the first one listens to |
| Step 4, code review: each quick search or change of tab during a fight added one more reading a second of the statistics, until the events paused | step 4, `statistics-follow` | the mark that a wait is running is cleared only by that wait |
| Step 4, code review: a search on Statistics let go of a selected achievement on the tab beneath that the filters hide | step 4, `statistics-search-beneath` | a shortcut around a shared path loses what that path keeps: take the path, then show or hide |
| Step 4, code review: eleven faults put in went unseen (a second round of values, the second to wait, values after a search, the arrow and the indent, the place in the list), and `tabs-all-hidden` started on the tab it falls back on | step 4, each fails when broken | what refreshes is tried twice in a row |
| Step 4, taint review: none. An error while a tab was drawn left the window half switched; only the first of the three values the game answers was checked for a secret | step 4, by reading | show the right lists first, then read the game |
| Step 5, taint review: none. The guild's number of members, whether a criterion is done and by whom were used before they were checked for a secret | step 5, `guild-secrets` | check every value that steers the code, not only the one shown |
| Step 5, code review: a category counted only the steps of a series the list shows, Blizzard counts them all | step 5, `guild-lists`, `guild-blizzards` | an expected value worked out with the call under test proves nothing: hold it against Blizzard's own function |
| Step 5, code review: a tooltip stayed open when the list was drawn anew under the mouse, and could then be of another row | step 5, `guild-tooltip` | a list that uses its rows again closes what a row opened |
| Step 5, code review: eleven faults put in went unseen (points, icon, description, the filter's names, two empty texts, criteria without names, the link, both switches), and `guild-members-game` never touched the addon | step 5, each fails when broken; the game step hovers rows now | a game step goes through the addon's own frame |
| Steps 4 and 5, in the game: a click on a long category stood the game still for 3 seconds; the suite had measured it and nothing held it to a limit | step 5, `FillList.lua`, `guild-fills`, `statistics-known`; `statistics-lists` fails on a click over 50 ms | a time a suite prints needs a limit in the suite |
| Step 5, review of the filling lists: a tooltip stayed open at the late redraw; a half-filled list stood still when drawn again; a guild achievement's id was used before it was checked for a secret; a skipped statistic was left out for the session | step 5, `guild-fills`, `statistics-known`, `statistics-hidden-places`; the secret by reading | work put off to a later frame takes along what was done before it |
| Step 5, in the game: the suite passed the limit on how long a script may run | step 5, it runs over several frames | a suite that walks all of the game's data pauses between its parts |
| Step 6, code review: an answer before the addon's data was whole showed earned achievements as not earned | step 6, `compare-whole` | "not there" and "no" need two different answers |
| Step 6, code review: hiding the whole interface ended the comparison | step 6, `compare-interface-hidden` | `OnHide` also fires when a parent hides: ask the window itself |
| Step 6, both reviews: the walk over the game's ids could run in one script at the answer, in combat | step 6, `compare-first` | work spread over the frames is never finished in one go at the end: what needs it waits |
| Step 6, taint review: no taint. Whether an id is a statistic was used before it was checked for a secret | step 6, by reading | |
| Step 6, code review: thirteen faults put in went unseen (secrets, the walk, a copy stopped halfway, the greyed button, places and widths) | step 6, each fails when broken | a stand-in that turns a secret into a plain "no" hides the missing check |
| Step 7, taint review: no taint. The divider gives a blocked action's message in combat | step 7, `player-menu` | Blizzard's divider, title and spacer mark themselves for the gamepad, which an addon may not do in combat |
| Step 7, both reviews: with another target since the menu opened, the entry compared with that one | step 7, `player-menu-opens` | a unit names a place, not a player: keep who it was |
| Step 7, code review: six wrong versions went unseen (the first opening by the entry, Guild as the first tab, more menus than Blizzard's, who counts as a player, who attacks, the tab of an open window) | step 7, `player-menu-first` and the sharper ones, each fails when broken | a stand-in checks its arguments, and gives two questions two answers |