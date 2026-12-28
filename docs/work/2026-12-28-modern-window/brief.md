# Brief: The modern window on Retail, first small version
Asked by Krowi (maintainer). Source: Krowi's decision of 27 December 2026 on a modern window, written down in [docs/work/2026-12-27-window-same-rules](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/work/2026-12-27-window-same-rules/brief.md) (*Decisions*, *What the modern window on Retail then still needs*).
Status: signed (agent, 2026-12-28)

It builds on that work's steps 2 to 5 ([PR 592](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/592), [593](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/593), [594](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/594), [595](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/595)), which are on `main`.

## What you want and why
Krowi decided: a modern achievement window of its own, outside the core. Today's window and the modern one both stay for good, both can be open at once, and switching is easy. Retail first, with Guild, Statistics and Compare from the start.

Today's window sits inside Blizzard's achievement frame and replaces Blizzard functions, which is where most of the addon's taint comes from. A frame of our own needs none of that. Whether it holds in combat was never tested.

This first version is the smallest one that answers the open questions: does our own window work next to today's, does it work in combat, and what should it look like. It has one tab, **Expansions**, with its categories on the left and their achievements on the right. That tab because it is the largest: the most categories, the deepest tree and the hardest test of speed.

**Players do not get this version.** Krowi's "Guild, Statistics and Compare from the start" stands: the window is offered to players when it has those. Until then it is on `main`, off, and its switch shows in debug mode only.

What it does:

| Part | First version |
|---|---|
| Frame | Blizzard's window frame with a round icon and title, as Collections has it, movable; it remembers its place |
| Left | The category tree of Expansions, with the same folding as today, and each category's counts |
| Right | The achievements of the selected category: icon, name, description, points, and the date when earned |
| Mouse on a row | The addon's own tooltip, with the objectives in it, as today |
| Click on a row | Selects it. A modifier click and a right click do what they do in today's window |
| Filters | Those of today's Expansions tab. They are changed in today's window, and both windows follow |

## Done when
1. **It shows the same.** Apart from a Summary (*Decisions*), it lists the same categories of Expansions, and for each the same counts, the same achievements in the same order and the same groups of merged small categories, as today's window does, with Merge Small Categories on and off and with each way of sorting. Evidence: what today's window lists is recorded on the build before the move and equals what the shared code gives after it (`results-file.lua -compare`); a headless scenario then checks that the modern window hands on every element of it.
2. **The two windows do not touch each other.** With both open, selecting, folding and scrolling in one changes nothing in the other, the highlighted row included, and a change such as watching an achievement does not throw the modern list back to its top. Only what asks for the other window by name moves it: its switch button, and *Go to* in the menu, which goes to today's window. Evidence: a scenario in the `window` suite in the game, and a screenshot with a different row of the same category selected in each.
3. **Both follow a change.** An earn, a filter, Merge Small Categories, the sorting, an excluded achievement, an achievement tracked or no longer tracked, and a data reload reach both open windows by the rules today's window has, and a category is counted once for the two. A change of zone shows at a window's next redraw or opening, as today: nothing listens for it. A closed window shows the change at its next opening. Evidence: headless scenarios.
4. **Opening, switching and closing** work as under *Decisions*. Evidence: scenarios in the game, and the `escape` suite with both windows open, in both orders, and at the very first opening.
5. **It leaves Blizzard's achievement window alone.** After a fresh login, opening it, selecting a category and an achievement and closing it leaves `Blizzard_AchievementUI` not loaded, with no saved Pop Out and no other addon that loads it. No Blizzard function is replaced, no Blizzard frame hooked or written to. Evidence: a check in the game; headless, the modern window's scenarios with every global that `Blizzard_AchievementUI` defines raising when it is read; the `blizzard-frames` and `globals` lint rules, and the taint review.
6. **It works in combat.** Every line of *The combat test* below passes; a failure in line 4 that today's window has on its own as well is written down and does not count. Only the game can show this.
7. **Off costs nothing.** With the switch off no frame, button or click of it exists. Memory after login is the same as before this work, within the spread of the runs. Today's window passes its suites on Retail and Mists, and none of its timed actions is more than 2 ms or 10% slower, whichever is larger, with the switch off and also with it on and the modern window closed after it was open. On Mists there is nothing of it at all, no row in the options either.
8. **It is not slower than today's window.** Its first opening, selecting the largest category and an earn while it is open take no more than the same in today's window, by the same limit. Each first opening is timed in a session of its own after a fresh login, up to the moment the full list and counts are there, today's opened on the same tab and category, with the loading of Blizzard's part in it, and both only once the addon's data is loaded. With both open, an earn may take as long as the two redraws together, but counts once. The frame is made at the first opening, not at login.
9. **Krowi approved the look** in the game, from the choices under *Decisions*.
10. **The texts** of the window, its buttons, the icon's tooltip and the switch are in all 11 languages.
11. **The old attempt is gone** (*Decisions*), and nothing outside `docs/work/` refers to its files.

## Decisions
**Decided by Krowi** (27 December 2026): its own window outside the core, both stay for good, both can be open at once, switching is easy, Retail first, Guild, Statistics and Compare from the start.

**The look, for Krowi to choose from screenshots.** Not a question yet: a look is judged in the real client, so the variants are built behind a temporary debug switch, on a branch that does not merge. Krowi gets one page with in-game screenshots and can switch them live; the switch lasts until a reload and is never saved. When none of a choice fits, or a mix does, that is built and shown again. The baseline is calm: Krowi found earlier header variants too busy. Asked one at a time, in this order:

| Choice | Variants (the baseline first) | What Krowi will notice |
|---|---|---|
| A. The rows | flat rows, thin line between, small icon, as Blizzard's mount list; or cards with a border and a larger icon; both with the description | how many achievements fit, how calm it looks |
| B. Earned, open and no longer obtainable | earned in full colour with its date, the rest dimmed, a small mark for *no longer obtainable*; or a coloured edge on each row | whether you see at a glance what is left |
| C. The category list | plain text, indented, with the counts at the right; or buttons with a progress bar | how much the left side draws the eye |
| D. The size | that of Collections (703 by 606); or wider, for longer descriptions | whether both windows fit side by side on the screen |

Each screenshot shows the same category with earned, open and no longer obtainable achievements in it, and one with both windows open. A light and a dark place in the game are not needed: the window is not see-through.

**Decided by the session:**

- **How it opens.** Two ways: Ctrl and a left click on the minimap icon, whose tooltip then has a line for it, as for the event timeline's Shift, and a button in the button row of today's window. Doing the first again closes it. Both go through slots that exist (`IconClicks`, `HeaderButtons`). A plain click on the icon, the micro button and every key open today's window, as now.
- **No key binding yet.** `Bindings.xml` is read on every client, whether a feature is on or not, so players would see a key for a window they cannot have. It comes with the version for players.
- **Switching.** Each window has a button that opens the other on the same category and achievement, and stays open itself. With no achievement selected here, none is selected there. The one in today's window is the button above. When today's window shows something the modern one does not have (another tab, a Summary, the search results), the modern one opens where it last was, or at its first category. When the other window is open already, it goes to the same place and comes to the front. When the modern one has no category to show, today's opens on Expansions where it last was there.
- **What else opens stays with today's window:** chat links, toasts, *Go to*, the calendar, the world map button, the search and the public functions. Which window answers becomes a slot later, when both can show everything.
- **Closing:** its X, Escape and Ctrl with a left click on the icon. Escape takes the window opened last first, whichever was clicked last, through the addon's own list (`gui:RegisterFrameForClosing`); against Blizzard's own windows it stands where the addon's windows stand today, and the game menu shows once none is open. The X must not go through Blizzard's `HideUIPanel`, which refuses in combat (`UIParentPanelManager.lua`, `CheckProtectedFunctionsAllowed`). Blizzard's button offers a way around it: `onCloseCallback` hides the frame and returns false. The frame is never entered in `UIPanelWindows`.
- **Its place.** The first time right of today's window when that fits on the screen, else in the middle: beside the frame itself when it exists, else reckoned from its saved or default place and normal width. Afterwards where it stood last, moved by the player or not, and never outside the screen. Always placed against the screen, never against Blizzard's frame. The window makes itself movable when it is made and saves its place itself, at the end of a drag and when it closes: the shared code for movable windows waits for Blizzard's window and saves only under a setting of its own. With *Make windows movable* off it cannot be dragged, from its next opening. No option for its place in this version. It is closed after a reload, and it keeps what was open in it for the session, except after the data was loaded again, when it starts over as today's window does.
- **When what is selected goes,** it does what today's window does: a category no longer listed gives way to the first one, an achievement the filters reject is let go, a category without achievements shows today's text. A click on the selected row lets it go.
- **Its own rows, not today's.** Today's row calls functions and uses templates of `Blizzard_AchievementUI` (`AchievementShield_SetPoints`, `AchivementGoldBorderBackdrop`), so using it would load Blizzard's window and end point 5. What a click does is shared, not copied.
- **What features add to a row.** The right-click menu (`AchievementMenu`) and the modifier clicks (`RowModifiers`) work on the modern row: it carries what they read of a row, its `Achievement`, its `Window` and `ToggleTracking`. What features draw on today's row is not asked for in this version: the guide and reward icons (`RowIcons`), the menu button (`RowParts`) and the guide under the objectives (`RowBlocks`). They are written for the parts of today's row. The menu has the guide and the rewards. Before players get the window, those slots need a contract both rows can keep.
- **A Pop Out is today's row,** so opening one loads Blizzard's part. It is the third thing here that does, after the switch button and *Go to*. Its `Open` loads that part itself; today only the start with saved Pop Outs does, and from a modern row it would raise an error.
- **The menu's lines for other places** (*first category*, *other locations*) look at the window the row is in, no longer always at today's. *Go to* itself keeps going to today's window. The menu's sections get the row they were opened from for that.
- **Tracking** is split: one function of the core tracks or untracks and says what happened, and each row draws its own mark. The modern row has a small check for a tracked achievement, in every look.
- **Merged small categories** (on by default) stand under a header with their name, as one quiet line of text. The options for the style and place of that header are about today's window. The tooltip needs no name then.
- **The highlighted row needs no change in today's window.** Blizzard's list writes `selected` on the thing a row stands for, and reads it back even in a list that keeps its own selection (`ScrollUtil.lua`, `IsElementDataSelected`). In the modern list a row stands for a small table of its own that holds the achievement, so the mark of one window never reaches the other. That takes away the step before this one ("step 8" of the earlier plan).
- **One place decides what a list shows.** Which categories and which achievements are listed, their order, and which belong to a merged category are local functions in the two list files of today's window. They move to a file of the core without frames, which both windows ask. It gives groups, a name and its achievements; each window makes its headers from them. That is a commit of its own with no change to be seen.
- **What the shared window code takes for granted goes** where the modern window needs it: a window says itself which category is its first; showing an achievement and letting a selection go are asked of the list, not of its scroll box; a window can be without a Summary and without the frame for objectives. The modern list keeps its small tables from redraw to redraw, so what is selected and where it stands stay.
- **Three things that only happen when Blizzard's window loads** are needed here without it. (1) The stand-ins for the tracking functions Retail no longer has (`addon.LoadBlizzardApiChanges`): functions of the addon stand beside them and need no loading; the stand-ins stay, since GW2_UI's skin reads one. (2) Setting the faction filters to the character's faction (`FilterButton.lua:22`): done once a session by whichever window opens first, so opening the second does not count everything again. (3) Blizzard's function for the points of a series, which sorting by points calls (`Filters.lua:447`): a function of the addon that walks the series as Blizzard's does, through the game's own previous achievement and not the addon's extra links, proven equal in the game for every achievement of a series, on Retail and Mists.
- **A category that is a Summary** is not listed in this version, nor anything below it, and the window starts at the first category it does list; with none, it shows today's text for no category. A category in the list has the tooltip and the click of today's, nothing on a right or modifier click. While the data loads, it shows the text today's window shows, and starts over when it is there.
- **Objectives under the selected row** are left for the next version; the tooltip has them.
- **Off by default, in debug mode only, on Retail only.** The registry declares every switch on by default; it gets a default per feature. The feature's files are listed in the `.toc` for Retail alone, as `Gui\FilesModern.xml` is, so on Mists nothing of it loads and the registry needs to know no clients. The switch is one row in the options' debug group, there only in debug mode, and stays as set when debug mode goes off. No section, no card and no help page of its own: those would show for every player. They come with the version for players. As with every feature, a switch takes effect after a reload.
- **Which settings it follows:** the filters and sorting, the tooltip's settings, the modifier keys and the setting that hides the date. Not those of today's look and size: compact rows, header styles, indentation, wheel speeds, the window's width and height, and *Reset view on open*.
- **Switching to an achievement the filters hide** shows it all the same, in the category it was opened from, as a chat link does in today's window.
- **No changelog line** until players can have the window.
- **The old attempt** (`Gui/Collections/`, May 2025, never loaded) goes. It was a seventh tab inside Blizzard's own Collections window, which writes on Blizzard's frame, so its place and its code cannot be used; its list also reads fields that are gone. What it is still good for, as a sketch: the inset with a category list 250 wide and a thin scroll bar, the vertical divider (`activities-divider-vertical`), and the place of the search box, the filter button and the progress bar above it, for later. Everything that names it goes with it: its include in `Gui/FilesModern.xml`, its line in `docs/backlog.md`, row 61 of `docs/codebase-analysis.md`, and what the lint and its lists say of it (`Check-Repo.ps1`, `Check-Repo.jobs`, `blizzard-api.allow`, `.luarc.json`, the tools' README). Its saved setting, which nobody can reach, keeps its declaration here, with an exception in `Check-Repo.ignore` that says why: taking it out is a migration.
- **Blizzard's frame templates** used are those in `Blizzard_SharedXML`, which is always loaded: `PortraitFrameTemplate`, `CollectionsBackgroundTemplate`, `WowScrollBoxList` and `MinimalScrollBar`.

Brief check: 2026-12-28, Sonnet, three times, the last on the text with steps in *Rollout*: 80 cases, 6 conflicts, 17 gaps; 92, 2 and 13; 102, 2 and 13; all settled in the text. Held against the code once, by a reader of its own: 15 findings, all settled above; the largest were the Pop Out, which needs Blizzard's window, the headers of merged categories, and how the place is remembered.

### The combat test
What it must prove, on Retail, with Krowi's own character fighting a target dummy; a session does what the kit lets it, and Krowi the rest. For each line: no "action blocked" message, no new error in BugGrabber, and no "script ran too long".

| # | In combat | Why it matters |
|---|---|---|
| 1 | After a fresh login, the first opening of the window ever, by Ctrl and click on the minimap icon | the frame is made and the largest tab counted for the first time, while the game allows a script less time |
| 2 | Selecting the largest category, folding, scrolling, selecting an achievement, the right-click menu without a Pop Out | everyday use |
| 3 | Closing by the X, by Escape and by the icon, and opening again | Blizzard's way of closing refuses in combat |
| 4 | Today's window open next to it, switching both ways, Escape twice | the two together; here Blizzard's part loads in combat, as it does today |
| 5 | Combat starting and ending while the window is open | nothing may become protected or stuck |
| 6 | Afterwards, still in combat: abilities, target, bags, map and game menu | shows that nothing of Blizzard's was tainted on the way; done once before line 4 and once after it, so that taint from today's window is told apart |

Line 1 is done with today's window not opened in that session. An achievement earned in combat is not waited for; the headless scenarios and the `earned` suite hold that.

The test is about our own window only. The addon replaces Blizzard's functions only once `Blizzard_AchievementUI` loads, so lines 1 to 3 run without them and line 4 with them. Line 1 first checks that it is not loaded, since another addon or a saved Pop Out can load it. The test does not answer the question of the [rebuild plan](https://claude.ai/artifact/CeUrvtctAgvHJmQJvZM11P) whether today's window could open in combat without them.

- **The state it starts from.** The addon's data is loaded, so line 1 counts for real. When another addon has loaded Blizzard's part, that addon goes off for the test. Every line runs on the baseline look; each other variant with a new kind of part gets lines 1 and 2 as well, each after a login of its own.
- **Line 2 includes** *Go to* and the modifier clicks. *Go to* opens today's window, and tracking runs Blizzard's objective tracker from the addon, so these two come after the first pass of line 6.
- **When line 1, 2, 3 or 5 fails, or line 6 in its first pass,** the cause is found and fixed; when it cannot be fixed, the work stops there and Krowi hears what that means for the modern window. The screenshots can go to Krowi before the test is done, with a line that says so; the chosen look merges only after it passed.
- **When line 4 fails, or line 6 only in its second pass,** the same is tried with the modern window switched off. Today's window has it on its own as well: a finding for today's window, and it does not count. Otherwise it is fixed before this work is done; when it cannot be fixed, the work is not done and Krowi hears that.
- **After a fix** the failed line and line 1 are done again.

## Rollout
Each step is a pull request, merged when its checks pass. No release is part of this.

1. **Shared list, nothing to be seen:** what a list shows moves to the core, with point 1's scenario written first against today's window; the addon's own functions for points and tracking; the old attempt taken out. Suites on Retail and Mists.
2. **The empty window** as a feature: the registry's default, the switch in debug mode, the frame with its title, its place, X and Escape, and its texts in 11 languages.
3. **The categories,** then 4. **the achievement list,** each with its scenarios.
5. **Opening and switching:** the icon's click and the two buttons.
6. **The look,** on a branch that does not merge: the variants behind a debug switch, in-game screenshots of each at the same place in the list, on one page for Krowi. `main` holds the baseline only.
7. **The combat test,** on the build of step 6. What a session can do itself with the kit it does; only the rest goes to one sitting with Krowi.
8. **The chosen look** merges, the rest goes with its branch; then the full suites and matrix.

A step that ships files merges after its suites passed in the game. Steps that come close together may share one game round on the newest build, as the steps before this work did.

After that, each with a brief of its own: Guild, Statistics and Compare; objectives under the row, search and filters; the other tabs; which window answers; skins; the key binding and the switch for players.

## Undo
Revert the merge commits, newest first. With the switch off the window is not there. A remembered place left in the saved positions does no harm.

## Areas of concern
- Data leaving the machine, money, anything irreversible: none.
- Live devices: in-game runs on an idle PC by the workspace's rule. The combat test may need Krowi for a part.
- **Taint:** the reason for this design. No hook, no replaced function, nothing entered in Blizzard's panel system. The right-click menu and the tooltip are today's. So is tracking: the game tells its objective tracker inside the call, so that then runs tainted, as it does after a click in today's window. No code of ours can prevent it, and here it can happen without today's window ever open.
- **Secret values:** the window reads achievement data, the addon's own counts and the current zone, as today's does, and nothing new.
- **Time in combat:** line 1 of the combat test. If the first count is too long for combat, it is spread over frames, not skipped, in and out of combat alike, with the text for loading data shown meanwhile; closed halfway, it stops and goes on at the next opening. *Done when* 8 then still holds for the time until everything is there.
- **Clients:** Retail only. WoW Forever has the same frame templates, but the addon does not load there yet. Step 1 changes shared code, so it is tested on Mists too.
- **Saved variables and migrations:** one more switch, one more remembered place, no change of shape, no migration.
- **Every locale and player-facing text:** few texts, in all 11 languages from the first commit that has them. The debug switch for the look has none, and goes.
- **Plugins and skins:** ElvUI, GW2_UI and EllesmereUI do not know the window; it shows unskinned. A plugin's tab does not appear in it.
- **Data snapshots and headless:** the data does not change; the headless model gets a second window.
- **Background jobs that allocate:** none. Hidden, it does nothing until it is shown; its button and icon click exist without a timer.

### Rules nothing enforces
- That the modern window itself never loads `Blizzard_AchievementUI` (its switch button, *Go to* and a Pop Out do): the check in the game sees it on the paths it walks; a new call on another path is for the review.
- That players do not get it before it has Guild, Statistics and Compare: the switch is held back by hand, and a release is Krowi's own decision.

## Needs you
The four choices of the look, from the page with screenshots. And what of the combat test a session cannot do itself, in one short sitting.

## Out of scope
- Guild, Statistics and Compare, the other tabs, search, filter button, Summary and objectives in the modern window. They are needed before players get it, not for this version.
- How today's window opens, and any change of it to be seen, apart from the new button, which is there only with the switch on.
- Mists and WoW Forever.
- Skins.