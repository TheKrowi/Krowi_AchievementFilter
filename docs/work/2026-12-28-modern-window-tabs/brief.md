# Brief: The modern window's other tabs, search, filters and Compare
Asked by Krowi (maintainer). Source: Krowi's decision of 27 December 2026, "Guild, Statistics and Compare from the start", and what [docs/work/2026-12-28-modern-window](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/work/2026-12-28-modern-window/brief.md) left for later.
Status: signed (agent, 2026-12-28)

## What you want and why
The first version of the modern window shows one tab, Expansions. To replace today's window for a player it needs the rest: the addon's other tabs, those of plugins, Guild and Statistics, a search, the filter button, and comparing with another player. This brief splits that into small steps. Each can be merged on its own, and players still get nothing until Krowi says so: the window stays off, with its switch in debug mode only, on Retail only.

What each step gains, for someone who has the window on:

| Step | What | What it gains |
|---|---|---|
| 0. A look at the game | does the game answer about guild, statistics and another player without Blizzard's achievement window loaded? Nothing ships | the steps after it rest on facts, not on a guess |
| 1. The addon's tabs | Achievements, Events, PvP and Specials beside Expansions, and the tabs plugins add | every achievement the addon knows can be reached, the Watch List and Current Zone included |
| 2. The filter button | the same menu as in today's window | filters and sorting change without going to today's window |
| 3. The search | a box that finds the same as today's | finding something without knowing where it is |
| 4. Statistics | the game's statistics with their values, in the calm look | no need for Blizzard's tab |
| 5. Guild | the guild's achievements in the same rows as the player's | the same |
| 6. Compare | your date and the other player's next to each other, on every tab but Guild | new: today comparing works only in Blizzard's own list; here also by expansion, event or your Watch List |
| 7. Compare from the player menu | an entry when you right-click a player | comparing without selecting the player first |
| 8. The look, combat, all suites | the choices below, the combat test for the new parts | Krowi has seen it, and it holds in a fight |

## Done when
1. **The tabs show the same.** On each tab of the addon and of a plugin, the modern window lists the same categories, counts, achievements and order as today's window does, apart from the Summary. The button of a tab the player hides in the options is not there from the window's next opening or tab click, and the order is that of the options. Evidence: the scenarios of the first version, run over every tab.
2. **The filters are the same ones.** On the addon's and plugins' tabs the menu has the same entries in the same order, and a change in either window reaches both. Guild and Statistics are apart (*Decisions*). Evidence: a scenario that compares the two menus entry by entry, and one per kind of change.
3. **The search finds the same,** in the same order, for a name, a part of a description, a reward, an id, `#` and `@`, with each search option on and off. Each window has a search of its own: typing in one changes nothing in the other, but for the category *Search Results*, which shows today's search in both. Evidence: both asked the same list of texts, in a scenario.
4. **Statistics and Guild show what Blizzard's tabs show:** the same categories, entries and values, read at the same moment, apart from Blizzard's Summary. Without a guild the tab shows its one line. Evidence: a comparison in the game against Blizzard's lists; for Guild on a character in a guild, and a look at the line on one without.
5. **Compare shows what Blizzard's shows** for the same player: the same dates, the same values of statistics and the same total of points. Evidence: a comparison in the game with a player nearby. That needs a second player; when a run finds none, it is said so and not counted as passed. Step 6 may merge without it, as the window is off; players do not get the window before it passed.
6. **It still leaves Blizzard's window alone.** Everything above, Compare included, works in a session in which `Blizzard_AchievementUI` never loads, and nothing of Blizzard's is hooked, replaced or written to; the entry in the player menu goes through the way Blizzard offers for it. Only the evidence that holds a list against Blizzard's loads it. Evidence: as in the first version, the check in the game, the headless globals that raise when read, lint and the taint review.
7. **It works in combat:** opening every tab for the first time, filtering, searching, and Compare, with nothing blocked. A value the game keeps secret there shows as `?` and gives no error. Evidence: a combat test as in the first version.
8. **Speed.** With the switch off, nothing is slower or larger than before this work, but for the size of the code itself, which is measured and written down. With it on: a tab's first opening, a search and a filter change take no longer than in today's window, by the limit of the first version (2 ms or 10%, whichever is larger); login takes no longer. Statistics, Guild and Compare are held against Blizzard's own lists, timed the same way. A search or a first count spread over frames in combat may take longer in all, but no frame of it longer than the whole takes out of combat. Closed, the window listens to nothing that comes often. Evidence: the `window` suite's times, and a scenario that counts what the statistics' event reads (`statistics-follow`; corrected while building: the `memory` suite is for jobs that run with every window closed).
9. **Krowi approved the look,** from the choices under *Decisions*.
10. **The texts** are in all 11 languages.

## Decisions
**Decided by Krowi:** Guild, Statistics and Compare from the start; Retail first (27 December 2026). A calm look (25 December 2026, about the headers).

**The look, for Krowi to choose from screenshots.** Shown on one page when step 6 is there, asked one at a time. The four choices of the first version (rows, earned and missed, categories, size) come first and hold for every tab; these come on top. Statistics, Guild and the filter button bring no choice of their own: they take the rows already chosen.

| Choice | Variants (the baseline first) | What Krowi will notice |
|---|---|---|
| E. Where the tabs are | along the bottom edge, as in Blizzard's windows; or a row of small icons down the right side; or one drop-down at the top | with a plugin there are eight tabs or more: do they fit, and how much do they draw the eye |
| F. What typing does | the list on the right becomes the results while there is text; or a short list drops down under the box, as today | the first keeps one list to look at; the second leaves your place in the list |
| G. Compare | two dates at the right of each row, yours and the other's; or two halves side by side, as Blizzard's | the first keeps the rows as they are; the second shows both at equal weight |

**Decided by the session:**

- **Which tabs.** Those the addon and plugins register (`KrowiAF.TabData`), then Guild and Statistics, each in the place and with the show switch the player gave it in the options (`tabs.order`, `tabs.show`). Blizzard's own Achievements tab is not offered: the addon's Achievements tab holds the same. A button an outside addon puts on Blizzard's window (`KrowiAF_RegisterTabButton` with a function of its own) opens a frame there, so it stays in today's window.
- **When a tab goes.** A change of these options shows at the window's next opening or tab click, as nothing announces it. Only the button goes, as in today's window: a tab that is open stays open, and one can still be reached by a search hit, by switching or by the player menu. With every button hidden the window opens where it last was, else on Expansions.
- **Which tab it opens on:** the one it last had in the session, else the first shown.
- **A tab counts at its first opening,** not at login and not when the window opens on another tab. The counts are shared, so one that today's window already made costs nothing. It starts at the first category it lists, with no achievement selected, and comes back to what it had for the rest of the session. When a first count takes too long for one frame in combat, it is spread over frames, as the first version decided. Before the addon's data is loaded, a tab and the search show today's text for that and fill when it is there.
- **Special categories** (Watch List, Current Zone and the others) stand on the tabs the player chose for them, as in today's window, and an empty one shows as it does there. The tabs follow an earn, a filter, a list and a change of zone by the rules of the first version. The category *Search Results* stays the one of today's search. The modern search does not fill it, which answers the question the [rules for windows](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/work/2026-12-27-window-same-rules/brief.md) left open.
- **Switching** goes to the same tab, category and achievement in the other window. From or to Guild and Statistics only the tab is taken along, since Blizzard's lists keep what is selected for themselves. From a Summary, or a tab the modern window does not have, it opens where it last was, as now. A search stays in its own window.
- **The filter button.** What the menu holds moves to a file of the core that both buttons ask, a commit of its own with nothing to be seen. On Guild the menu has only All, Earned and Not Earned, for the session, not saved and for this window only. On Statistics the button is greyed. The addon's filters say nothing about either, because the addon has no data on them.
- **The search.** Finding moves to a file of the core without frames, as the lists did. It follows the options that say what is searched, and from how many characters. It looks through the achievements the addon knows, on every tab, so not through Guild and Statistics; with one of these open, a hit goes to the tab it is on. A click on a hit selects it in its category, on whatever tab that is, and empties the box; which category, and that it shows although the filters hide it, is decided by the code today's hits use. With too few characters the window shows what it showed before; with no hits, one line that says so. New text or Escape stops a search that is still running; until it is done, the list stays as it was. A click on a tab, a category or the switch button empties the box too. Escape while the box is not being typed in closes the window, as everywhere. In the short list (F) the last line opens the full list, as today. In the full list a hit is a row like any other, with its tooltip, right-click menu and modifier clicks; in the short list only the click works. While hits show, the filter button has the addon's menu, whatever tab is open. Escape in the box first empties it, then lets it go; only then does Escape close the window.
- **Statistics** come from the game each time a category is opened: its own first, then each category below it under a quiet line with its name, as Blizzard groups them. While the tab is open, the values that can be seen are read again at most once a second after the game says something changed, and one that scrolls into view is read then. Closed or on another tab, nothing listens. A click does nothing, with a modifier key or without, as on Blizzard's rows (corrected while building: they have no chat link).
- **Guild** has rows of the same kind, made from what the game says. The right-click menu, tracking, exclude and the Watch List are for achievements the addon knows, so they do nothing here. The tooltip names the members who earned it, as Blizzard's does; the names are asked of the game when the tooltip opens and kept nowhere. What arrives later, such as the names, is filled in when the game says so; until then the tooltip is without them. What is shown is read anew each time the tab or the window opens, for Statistics as well. While the tab is open it follows a guild achievement earned and joining or leaving a guild. Without a guild the tab shows one line saying so. When the game has guild achievements switched off (`AreGuildAchievementsEnabled`) there is no tab.
- **Compare is a mode, not a tab.** A button in the window starts it with the selected target, and the header then says who it is with. Every tab but Guild shows the other's date or value beside yours; the categories' counts and the filters stay yours. While nothing is compared, the button is greyed without a target that is a player who can be inspected, with the reason in its tooltip. While comparing it always works, and ends it; so does closing the window. Another target changes nothing: to compare with someone else, end it and start again, or use the player menu, which goes over to the new player at once. Going to another tab or to today's window leaves it on until this window closes; Guild shows its rows without the other side, and on coming back it is there again. The results of a search show the other's side too, also when Guild is the open tab. With yourself as the target the button is greyed. The header shows the other's name and total of points.
- **The other's data arrives later.** Until the game says it is there, the other's side is empty and the header says it is waiting. Without an answer after ten seconds the header says that there is none; one that comes later still is shown. Not earned by the other reads *Incomplete*, as in Blizzard's list, a statistic the other has no value for `--`, as in Blizzard's, and a value the game hides `?`, so that these never look the same. Walking away afterwards changes nothing: what came stays.
- **The other's side is copied the moment it arrives.** The game compares with one player at a time, for all addons together, and whoever asks last or clears it ends it for everyone: Method Raid Tools clears it 0.3 seconds after every answer unless Blizzard's window is open (step 0). So when the answer comes and names the player asked for, the window copies everything it may show at once: what the other earned with the dates, the statistics and the total of points (6 ms in step 0). From then on it reads only its copy, and nothing another addon or Blizzard's window does to the game's comparison changes it. An answer about someone else is not ours: the window goes on waiting. It never clears the game's comparison itself, so it takes nothing from another addon either. The copy is dropped when the comparison ends and is never saved. What the other earns after that moment shows when the comparison is started again.
- **Blizzard's window reacts to every such answer,** whoever asked, once it has been loaded in the session: it goes back to its first category, and when that is its Summary it gives a Lua error in its own file (`AchievementFrameComparison_UpdateStatusBars` gets `"summary"`). Nothing is broken by it: only that window loses its place, and only a player who shows Lua errors sees it. It cannot be kept from happening without changing Blizzard's window, so it is left as it is and written down. In a session in which today's window was not opened it does not happen.
- **The player menu** gets one entry of the addon's, *Compare in the modern window*, through the way Blizzard offers for it (`Menu.ModifyMenu`), below its own. It is there for the same players as Blizzard's own entry, and greyed when they cannot be inspected; never for yourself. It opens the window when it is closed, on the tab it last had, or on Expansions when that is Guild. It is a step of its own because it is the only place where the window touches one of Blizzard's menus. When the taint review or the combat test finds anything against it, it is left out, and the button stays.
- **Secret values.** Another player's name and achievements, guild members' names, and any value the game may hide are checked before they are used (`canaccessvalue`). One that is hidden shows as `?`.
- **When step 0 says no.** If the game answers one of the three only with Blizzard's window loaded, that part is not built, and Krowi hears what the choice then is: load Blizzard's window for it, or leave it in today's window.
- **The step for the search changes shared code,** as the filter button's does, so both are also tested on Mists; nothing of the window loads there.

Brief check: 2026-12-28, Sonnet, 80 cases, 7 conflicts, 25 gaps: all settled in the text above. The largest were how the window notices that Blizzard's took over the comparison, what waiting, hidden and not earned look like, and what Compare does on another tab. Run again on the revised text: 171 cases, 6 conflicts, 19 gaps, all settled above; the largest was a tab whose button is hidden, which now behaves as in today's window.

## Rollout
Steps 0 to 7 in the table's order, each a pull request that merges after its suites passed in the game; steps close together may share one game round. A finding in step 0 changes this brief before the step it is about. The look of step 8 is built on a branch that does not merge; the chosen one merges, and the rest goes with the branch. No release is part of this.

What the window then still needs before players can have it, each with a brief of its own: a Summary to start on, the objectives under the selected row and what features draw on a row, which window a chat link or a toast opens, skins, a key, its options and help page, and Krowi's yes.

## Undo
Revert the merge commits, newest first. With the switch off nothing of it is there. No saved data changes shape.

## Areas of concern
- Data leaving the machine, money, anything irreversible: none. Comparing asks the game about a player, as Blizzard's own comparison does.
- Live devices: in-game runs on an idle PC by the workspace's rule. Point 5 needs another player nearby, not Krowi.
- **Taint:** no hook, no replaced function. The entry in the player menu is the one contact with a Blizzard menu.
- **Secret values:** new here, since another player's data is read for the first time.
- **Time in combat:** the search walks about 8400 achievements at once, as today's does. When it is stopped in a fight, it is spread over frames.
- **Background jobs that allocate:** the statistics' event, which comes often. Only while that tab is shown, at most once a second, and nothing is made when no value changed.
- **Clients:** Retail only; steps 2 and 3 move shared code, so Mists runs too.
- **Saved variables and migrations:** none. The tab, the search and Guild's filter last for the session.
- **Every locale and player-facing text:** few new ones, in all 11 languages; the game's own texts where it has them.
- **Plugins and skins:** a plugin's tab works without a change to the plugin. Skins do not know the window yet.
- **Data snapshots and headless:** the data does not change; the headless model gets answers for guild, statistics and a compared player.

### Rules nothing enforces
- That players do not get it before Krowi says so: the switch is held back by hand.
- That a new call to the game about another player checks for a secret value: the review.

## Needs you
The choices E, F and G, from the page with screenshots, after the four that are asked now. Nothing before that.

## Out of scope
- What *Rollout* lists for later.
- Searching through Guild and Statistics.
- Counts of the other player per category.
- Mists and WoW Forever.