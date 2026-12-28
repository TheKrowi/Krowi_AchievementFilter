# Brief: The modern window on Retail, first small version
Asked by Krowi (maintainer). Source: Krowi's decision of 27 December 2026 on a modern window, written down in [docs/work/2026-12-27-window-same-rules](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/work/2026-12-27-window-same-rules/brief.md) (*Decisions*, *What the modern window on Retail then still needs*).
Status: draft

This is a brief only; nothing is built yet. It builds on that work's steps 2 to 5 ([PR 592](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/592), [593](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/593), [594](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/594), [595](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/595)), which must be on `main` first.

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
1. **It shows the same.** Apart from a Summary (*Decisions*), it lists the same categories of Expansions, and for each the same counts and achievements in the same order, as today's window does, with Merge Small Categories on and off and with each way of sorting. Evidence: a headless scenario over the whole tab, on the Retail data.
2. **The two windows do not touch each other.** With both open, selecting, folding and scrolling in one changes nothing in the other, the highlighted row included. Only what asks for the other window by name moves it: its switch button, and *Go to* in the menu, which goes to today's window. Evidence: a scenario in the `window` suite in the game, and a screenshot with a different row of the same category selected in each.
3. **Both follow a change.** An earn, a filter, Merge Small Categories, the sorting, an excluded achievement, a change of zone and a data reload reach both open windows by the rules today's window has, and a category is counted once for the two. A closed window shows the change at its next opening. Evidence: headless scenarios.
4. **Opening, switching and closing** work as under *Decisions*. Evidence: scenarios in the game, and the `escape` suite with both windows open, in both orders.
5. **It leaves Blizzard's achievement window alone.** After a fresh login, opening it, selecting a category and an achievement and closing it leaves `Blizzard_AchievementUI` not loaded. No Blizzard function is replaced, no Blizzard frame hooked or written to. Evidence: a check in the game, the `blizzard-frames` and `globals` lint rules, and the taint review.
6. **It works in combat.** Every line of *The combat test* below passes; a failure in line 4 that today's window has on its own as well is written down and does not count. Only the game can show this, with Krowi at a target dummy.
7. **Off costs nothing.** With the switch off no frame, button or click of it exists. Memory after login is the same as before this work, within the spread of the runs. Today's window passes its suites on Retail and Mists, and none of its timed actions is more than 2 ms or 10% slower, whichever is larger, with the switch off and also with it on and the modern window closed. On Mists there is nothing of it at all, no row in the options either.
8. **It is not slower than today's window.** Its first opening, selecting the largest category and an earn while it is open take no more than the same in today's window, by the same limit. Each first opening is timed in a session of its own after a fresh login, up to the moment the full list and counts are there, today's opened on the same tab, with the loading of Blizzard's part in it, and both only once the addon's data is loaded. With both open, an earn may take as long as the two redraws together, but counts once. The frame is made at the first opening, not at login.
9. **Krowi approved the look** in the game, from the choices under *Decisions*.
10. **The texts** of the window's title, its buttons, the icon's tooltip, the switch and the help page are in all 11 languages.
11. **The old attempt is gone** (*Decisions*), and nothing outside the old work folders refers to its files.

## Decisions
**Decided by Krowi** (27 December 2026): its own window outside the core, both stay for good, both can be open at once, switching is easy, Retail first, Guild, Statistics and Compare from the start.

**The look, for Krowi to choose from screenshots.** Not a question yet: a look is judged in the real client, so step 2 builds the variants behind a temporary debug switch. Krowi gets one page with in-game screenshots and can switch them live; the switch lasts until a reload and is never saved. When none of a choice fits, or a mix does, that is built and shown again. The baseline is calm: Krowi found earlier header variants too busy. Asked one at a time, in this order:

| Choice | Variants (the baseline first) | What Krowi will notice |
|---|---|---|
| A. The rows | flat rows, thin line between, small icon, as Blizzard's mount list; or cards with a border and a larger icon; both with the description | how many achievements fit, how calm it looks |
| B. Earned, open and no longer obtainable | earned in full colour with its date, the rest dimmed, a small mark for *no longer obtainable*; or a coloured edge on each row | whether you see at a glance what is left |
| C. The category list | plain text, indented, with the counts at the right; or buttons with a progress bar | how much the left side draws the eye |
| D. The size | that of Collections (703 by 606); or wider, for longer descriptions | whether both windows fit side by side on the screen |

Each screenshot shows the same category with earned, open and no longer obtainable achievements in it, and one with both windows open. A light and a dark place in the game are not needed: the window is not see-through.

**Decided by the session:**

- **How it opens.** Two ways: Ctrl and a left click on the minimap icon (Shift is taken by the event timeline), and a button in the button row of today's window. Doing the first again closes it. Both go through slots that exist (`IconClicks`, `HeaderButtons`). A plain click on the icon, the micro button and every key open today's window, as now.
- **No key binding yet.** `Bindings.xml` is read on every client, whether a feature is on or not, so players would see a key for a window they cannot have. It comes with the version for players.
- **Switching.** Each window has a button that opens the other on the same category and achievement, and stays open itself. With no achievement selected here, none is selected there. The one in today's window is the button above. When today's window shows something the modern one does not have (another tab, a Summary, the search results), the modern one opens where it last was, or at its first category. When the other window is open already, it goes to the same place and comes to the front.
- **What else opens stays with today's window:** chat links, toasts, *Go to*, the calendar, the world map button, the search and the public functions. Which window answers becomes a slot later, when both can show everything.
- **Closing:** its X, Escape and Ctrl with a left click on the icon. Escape takes the window opened last first, whichever was clicked last, through the addon's own list (`gui:RegisterFrameForClosing`). The X must not go through Blizzard's `HideUIPanel`, which refuses in combat (`UIParentPanelManager.lua`, `CheckProtectedFunctionsAllowed`). Blizzard's button offers a way around it: `onCloseCallback` hides the frame and returns false. The frame is never entered in `UIPanelWindows`.
- **Its place.** The first time right of today's window when that fits on the screen, else in the middle, reckoned from the saved or default place and the normal width of today's window, so its frame is not needed. Afterwards where it stood last, moved by the player or not, and never outside the screen. Always placed against the screen, never against Blizzard's frame. The place is one more entry in the saved positions, which are already kept by name. It is closed after a reload, and it keeps what was open in it for the session, except after the data was loaded again, when it starts over as today's window does.
- **When what is selected goes,** it does what today's window does: a category no longer listed gives way to the first one, an achievement the filters reject is let go, a category without achievements shows today's text. A click on the selected row lets it go.
- **Its own rows, not today's.** Today's row calls functions and uses templates of `Blizzard_AchievementUI` (`AchievementShield_SetPoints`, `AchivementGoldBorderBackdrop`), so using it would load Blizzard's window and end point 5. What a click does is shared, not copied.
- **The highlighted row needs no change in today's window.** Blizzard's list writes `selected` on the thing a row stands for, and reads it back even in a list that keeps its own selection (`ScrollUtil.lua`, `IsElementDataSelected`). In the modern list a row stands for a small table of its own that holds the achievement, so the mark of one window never reaches the other. That takes away the step before this one ("step 8" of the earlier plan).
- **One place decides what a list shows.** Which categories and which achievements are listed, and their order, are local functions in the two list files of today's window. They move to a file of the core without frames, which both windows ask. That is a commit of its own with no change to be seen. Showing an achievement goes through the list itself, not through its scroll box, so that each window can do it in its own way.
- **Two things that only happen when Blizzard's window loads** are needed here without it: setting the faction filters to the character's faction (`Gui/WindowFrames/FilterButton/FilterButton.lua:22`), and Blizzard's function for the points of a series, which sorting by points calls (`Filters.lua:447`). The window sets the filters at its first opening when they were not set yet; the points get a function of the addon's own that gives the same number.
- **A category that is a Summary** is not listed in this version, nor anything below it, and the window starts at the first category it does list; with none, it shows today's text for no category. A category in the list has the tooltip and the click of today's, nothing on a right or modifier click. While the data loads, it shows the text today's window shows, and starts over when it is there.
- **Objectives under the selected row** are left for the next version; the tooltip has them.
- **Off by default, in debug mode only, on Retail only.** The registry declares every switch on by default and knows no clients. It gets both: a default, and the clients a feature is for. With debug mode off the row is hidden, and a switch turned on stays on. As with every feature, a switch takes effect after a reload. The help page shows when the switch does.
- **No changelog line** until players can have the window.
- **The old attempt** (`Gui/Collections/`, May 2025, never loaded) goes. It was a seventh tab inside Blizzard's own Collections window, which writes on Blizzard's frame, so its place and its code cannot be used; its list also reads fields that are gone. What it is still good for, as a sketch: the inset with a category list 250 wide and a thin scroll bar, the vertical divider (`activities-divider-vertical`), and the place of the search box, the filter button and the progress bar above it, for later. Its line in `docs/backlog.md`, row 61 of `docs/codebase-analysis.md` and its line in `.claude/tools/Check-Repo.jobs` go with it. Its saved setting, which nobody can reach, keeps its declaration here: taking it out is a migration.
- **Blizzard's frame templates** used are those in `Blizzard_SharedXML`, which is always loaded: `PortraitFrameTemplate`, `CollectionsBackgroundTemplate`, `WowScrollBoxList` and `MinimalScrollBar`.

Brief check: 2026-12-28, Sonnet, 80 cases, 6 conflicts, 17 gaps: all settled in the text above. The largest were *Go to* moving the other window, what a failure in line 4 means, when the look is built and judged, and how the first opening is timed. Run again on the revised text: 92 cases, 2 conflicts, 13 gaps, all settled above; none changes what is built.

### The combat test
What it must prove, on Retail, with Krowi's own character fighting a target dummy. For each line: no "action blocked" message, no new error in BugGrabber, and no "script ran too long".

| # | In combat | Why it matters |
|---|---|---|
| 1 | After a fresh login, the first opening of the window ever, by Ctrl and click on the minimap icon | the frame is made and the largest tab counted for the first time, while the game allows a script less time |
| 2 | Selecting the largest category, folding, scrolling, selecting an achievement, the right-click menu | everyday use |
| 3 | Closing by the X, by Escape and by the icon, and opening again | Blizzard's way of closing refuses in combat |
| 4 | Today's window open next to it, switching both ways, Escape twice | the two together; here Blizzard's part loads in combat, as it does today |
| 5 | Combat starting and ending while the window is open | nothing may become protected or stuck |
| 6 | Afterwards, still in combat: abilities, target, bags, map and game menu | shows that nothing of Blizzard's was tainted on the way; done once before line 4 and once after it, so that taint from today's window is told apart |

Line 1 is done with today's window not opened in that session. An achievement earned in combat is not waited for; the headless scenarios and the `earned` suite hold that.

The test is about our own window only. The addon still replaces its Blizzard functions in that session, for today's window. So it does not answer the question of the [rebuild plan](https://claude.ai/artifact/CeUrvtctAgvHJmQJvZM11P) whether today's window could open in combat without them.

If line 1, 2, 3, 5 or 6 fails, the cause is found and fixed before Krowi is asked about the look; when it cannot be fixed, the work stops there and Krowi hears what that means for the modern window. A failure in line 4 does not hold up the look, but it is fixed before this work is done, unless today's window has it on its own as well, which is tried in the same sitting with the modern window switched off; then it is a finding for today's window. When it cannot be fixed, Krowi hears that too. After a fix the failed line and line 1 are done again, in a later sitting. The variants of the look are all in the build the test runs on, so the chosen one needs no second test; a new variant with a new kind of part does, for lines 1 and 2.

## Rollout
Each step is a pull request, merged when its checks pass. No release is part of this.

1. **Shared list, nothing to be seen:** what a list shows moves to the core, with point 1's scenario written first against today's window. The own points function, the registry's default and clients, and the old attempt taken out. Suites on Retail and Mists.
2. **The window in its baseline look,** off by default, with points 1 to 5, 7 and 8, its texts in 11 languages, and the variants of the look behind a debug switch.
3. **One sitting with Krowi** at the PC: the combat test, then the look, one choice at a time. Combat first, so that nobody judges the look of a window that cannot work.
4. **The chosen look,** the other variants taken out, the help page with its picture, and the full suites and matrix.

After that, each with a brief of its own: Guild, Statistics and Compare; objectives under the row, search and filters; the other tabs; which window answers; skins; the key binding and the switch for players.

## Undo
Revert the merge commits, newest first. With the switch off the window is not there. A remembered place left in the saved positions does no harm.

## Areas of concern
- Data leaving the machine, money, anything irreversible: none.
- Live devices: in-game runs on an idle PC by the workspace's rule. The combat test needs Krowi.
- **Taint:** the reason for this design. No hook, no replaced function, nothing entered in Blizzard's panel system. The right-click menu and the tooltip are today's.
- **Secret values:** the window reads achievement data, the addon's own counts and the current zone, as today's does, and nothing new.
- **Time in combat:** line 1 of the combat test. If the first count is too long for combat, it is spread over frames, not skipped, in and out of combat alike, with the text for loading data shown meanwhile. *Done when* 8 then still holds for the time until everything is there.
- **Clients:** Retail only. WoW Forever has the same frame templates, but the addon does not load there yet. Step 1 changes shared code, so it is tested on Mists too.
- **Saved variables and migrations:** one more switch, one more remembered place, no change of shape, no migration.
- **Every locale and player-facing text:** few texts, in all 11 languages from the first commit that has them. The debug switch for the look has none, and goes.
- **Plugins and skins:** ElvUI, GW2_UI and EllesmereUI do not know the window; it shows unskinned. A plugin's tab does not appear in it.
- **Data snapshots and headless:** the data does not change; the headless model gets a second window.
- **Background jobs that allocate:** none. Hidden, it does nothing until it is shown; its button and icon click exist without a timer.

### Rules nothing enforces
- That the modern window itself never loads `Blizzard_AchievementUI` (its switch button and *Go to* do, since they open today's window): the check in the game sees it on the paths it walks; a new call on another path is for the review.
- That players do not get it before it has Guild, Statistics and Compare: the switch is held back by hand, and a release is Krowi's own decision.

## Needs you
Nothing now. Later, in step 3, one sitting at the PC: the combat test at a target dummy, then the four choices of the look.

## Out of scope
- Guild, Statistics and Compare, the other tabs, search, filter button, Summary and objectives in the modern window. They are needed before players get it, not for this version.
- How today's window opens, and any change of it to be seen, apart from the new button, which is there only with the switch on.
- Mists and WoW Forever.
- Skins.