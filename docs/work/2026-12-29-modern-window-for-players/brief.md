# Brief: What the modern window still needs before players get it
Asked by Krowi (maintainer). Source: Krowi's decision of 27 December 2026 on a modern window that stays for good next to today's, and what the *Rollout* of [docs/work/2026-12-28-modern-window-tabs](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/work/2026-12-28-modern-window-tabs/brief.md) left for later.
Status: signed (agent, 2026-12-29)

## What you want and why
The modern window has every tab, the search, the filters, Guild, Statistics and Compare. A player who used it for a week would still miss things, and could not reach it by a key or a click on a chat link. This brief lists everything today's window can do that the modern one can't, decides for each whether it comes, and splits the work into steps. Players get nothing until Krowi says so: the window stays off, with its switch in debug mode only, on Retail only.

The whole list, one line per setting, slot, way to open and feature: [inventory.md](inventory.md). In short:

| Today's window | The modern one now | Step |
|---|---|---|
| a selected achievement opens: whole description, reward, objectives, the steps of a series | only highlighted; the objectives are in the tooltip | 1 |
| marks on a row: watched, excluded, shown for now, temporarily obtainable, warband, faction; the guide and reward icons; a box to track with | a check for tracked, a cross for no longer obtainable, a dimmed icon | 2 |
| watch, track, exclude, link in chat by a modifier click or the right-click menu | works, never proven by a test that does the real thing | 2 |
| the key bindings, the micro button, the minimap icon, chat links, toasts, *Go to*, the calendar and the map button open it | only Ctrl with a click on the minimap icon, and the switch button | 3 |
| the back and forward buttons of the browsing history, and their keys | nothing | 4 |
| the points in the header with the tooltip per character; the calendar and timeline buttons; the search's options button | nothing | 4 |
| a Summary to start on: the latest achievements and a bar per category | opens on the first category | 5 |
| its options and a help page | a row among the debug options | 6 |
| the skins of ElvUI, GW2_UI and EllesmereUI | nothing | 7 |

## Done when
1. **A selected achievement shows what today's shows,** on the addon's tabs and with the differences under *Step 1*: its whole description, its reward, and its objectives or the steps of its series, with the same ones done, and follows the game while it is open. Evidence: a scenario that holds both windows against each other for an achievement of each kind (text objectives, bars, achievements as objectives, a series, none), and one in the game over a whole category.
2. **A row says what today's says** (*Step 2* has the exceptions), in the form chosen under I, and a modifier click for watching, tracking, excluding and a link in chat really does it, in both windows. Evidence: scenarios that do the real click and read the saved list, the tracker and the row.
3. **One setting says which window opens,** and every way to open listed in the inventory follows it, in combat too, apart from the exceptions under *Step 3*. With today's chosen, nothing differs from now for who never opens the modern window. Evidence: a scenario per way, for both values; the combat test.
4. **Browsing back and forward works in each window,** and the header shows the points and the features' buttons. Evidence: scenarios.
5. **The start page shows the same** latest achievements, categories and numbers as today's Summary, on each tab that has one. Evidence: a scenario that holds the two against each other.
6. **The window has its section in the options and a help page,** in all 11 languages, and every setting under *Layout* that does nothing in the modern window says so. Evidence: the `options`, `features` and `help` suites, lint.
7. **The three skins cover it:** with each, no part of the window keeps Blizzard's look where that skin changes it in today's window. Evidence: a run and screenshots per skin.
8. **It still leaves Blizzard's window alone:** everything here works in a session in which `Blizzard_AchievementUI` never loads, except what *Decisions* names. Evidence: as in the first version, plus the taint review of each step.
9. **Speed.** Off, it costs nothing but the size of its code. On, no action takes more than 2 ms or 10% longer than the same in today's window, whichever is larger; login takes no longer; closed, it listens to nothing that comes often. Opening the achievement with the most objectives takes no more than today's, the first time in a session as well as after. What today's window has no counterpart for stays under 10 ms. Evidence: the times of the `modern` and `window` suites.
10. **Krowi approved the look,** and gave the yes to let players have it.

## Decisions
**Decided by Krowi:** both windows stay for good, both can be open at once, switching is easy, Retail first (27 December 2026). The window goes on without a release until Krowi's yes.

**The look, for Krowi to choose from screenshots,** on top of the choices A to G that are still open. The steps are built with the first variant and wait for nothing.

| Choice | Variants (the baseline first) | What Krowi will notice |
|---|---|---|
| H. The opened achievement | the row grows, objectives in small text under the description; or a fixed panel under the list | the first keeps everything in place; the second never moves the list |
| I. The marks on a row | small icons in a line under the points; or only with the mouse on the row, which then says less at a glance | how busy a list looks |
| J. The start page | the latest achievements above, thin bars below; or both side by side | what the eye meets first |

**Decided by the session:**

*Step 1, the opened achievement*
- **What it shows,** from top to bottom, under the row's own two lines: the whole description in place of the cut one, only when it was cut; the reward, in the game's own words; then the objectives. An earned achievement of a series shows the steps of the series instead of objectives, as today's does.
- **The objectives** are the same as in today's window, in the game's order within three groups: bars first, then text, then achievements. Text goes in as many columns as fit, by the player's options for objectives (two columns by force, from how many, and cut, run over or a line of its own). One without a name, which today shows as an empty line, shows its count (*3 / 10*) when the game has one, and is left out when it has none. This is on purpose not what today's shows.
- **An achievement as an objective or a step** has its tooltip, a click goes to it in this window, and a right click opens its menu. One the addon does not know, or has in no category, does nothing on a click here, nor on a right click when it is not known. A modifier click on it is a click.
- **A row with nothing more to show** stays as high as it was and is only highlighted.
- **The list does not jump.** The other rows keep their places as far as the scroll range allows, and the opened row is then moved into view only when part of it is outside; one higher than the list shows its top. A second click closes it. A modifier click leaves the open one as it is. One at a time in a window; it opens however it was selected, by a click, a link, *Go to*, a search or the history. A filter, the sorting, an earn, or closing and opening the window leave it open while it is still listed; another category lets it go, and each tab keeps its own. One that goes from the list is let go for good. Going again to the one that is open leaves it open. Only a click or going to it moves it into view; a redraw does not. When the window opens on the start page (step 5), the tab still has it.
- **It follows the game:** when the game says objectives changed, the opened one is read again, at most once a second with nothing lost in between, only while it is on screen or scrolled out in the open list, and drawn only when something is different. An earn redraws at once through the list. Closed, on another tab of the game's, or with none selected, nothing listens; it is read again when it shows again. The game is told which achievement is open (`SetFocusedAchievement`), as Blizzard's window and today's do, so that it sends the progress. It knows one: the last selected in either window, and closing gives nothing back, as now, so with both windows open only that one is sure to follow at once.
- **Not opened:** the results of a search, where a click goes to the achievement; the rows of Guild, whose tooltip has the criteria and the members, which is left out for good unless Krowi misses it. In Compare the opened part is about the player; the other's side stays the date on the row.
- **What features add below** (the guide's steps) comes in step 2, with the contract for the slots; until then the guide is in the menu and the tooltip.

*Step 2, the row*
- **A contract for the slots,** so a feature draws on both rows without knowing which: the row hands out an icon with `Texture`, `Lines`, `Text`, `Color`, `Data` and the callbacks that today's icon has, and the block under the objectives gets a frame with a width and returns its height. Both held already once looked at: the guide's block and the side panels use nothing else of today's row, so only the contract's words changed. The menu button on a row (`RowParts`) does not come: a right click does the same everywhere.
- **The marks** are today's icons, from one place both rows ask, with the same settings. The colour of the header for warband and temporarily obtainable does not come, as there is no header; the icons say it, and with their setting off the row says nothing. The faction shows as a mark too, when its settings are on; its transparency is for the large emblem of today's and does nothing here. Five marks stand in the line under the points, more go on left of the points. While comparing, the other's date has that place and the marks are away; the tooltip and the menu still tell.
- **The check for tracked** stays visible on every tracked row, as do the cross and the dimmed icon. On the row under the mouse and on the opened one it can also be clicked, tracked or not; an earned one that can't be tracked has none.

*Step 3, which window opens*
- **One setting,** *Achievement Window*, with *Classic Window* and *Modern Window*; Classic unless the player changes it. It acts at once, without a reload. With the feature off, or on a client without the modern window, everything opens today's.
- **It governs** the addon's key bindings, the micro button, a plain click on the minimap icon, chat links and the addon's tooltips, a Pop Out's click, a row of the calendar, the reminders, the map button, Current Zone, the public functions, and Blizzard's own ways that already pass through the addon's functions: a toast, the tracker, the game's key, `/achievements`. No Blizzard function is replaced that is not replaced now. Blizzard's own ways load Blizzard's window before the addon is asked; that is Blizzard's doing and stays. They often toggle the window and select an achievement in it right after, so with the modern one chosen the toggle waits for the next frame and a selection takes its place; the game's key opens it where it was last, since the tab it opens today is Blizzard's own.
- **What the modern window can't show opens today's** whatever the setting: Blizzard's own Achievements tab, a tab of an outside addon that is a button on Blizzard's window, a guild achievement or an id the addon has in no category, Blizzard's own Compare entry, and the pet journal's achievement button, which goes to a category of Blizzard's. While the addon's data still loads, each way does what it does now: it says so and opens nothing, or opens the chosen window with its text for that; what can't be told yet counts as known.
- **Inside a window a click stays in that window,** *Go to* included, whichever is chosen; what the modern one can't show opens today's from there too. The game does not say where a selection comes from, so while today's window has one of Blizzard's tabs open, one through Blizzard's functions counts as made there. *Show me* in the help and the browsing history stay today's, until steps 6 and 4. The menu of anything outside the two windows follows the setting. This changes *Go to* from a modern row, which goes to today's window now.
- **The two settings about opening** (*Reset view on open*, *Toggle window once opened*) hold for whichever window opens.
- **Ctrl with a click on the minimap icon** and a new key open the window that is not the chosen one. The new key is there on Retail only; when the game does not allow a key for one client, it stays out and the existing keys follow the setting. Players would see the key and the setting, so until step 6 the setting has its row among the debug options and the key waits for step 6.
- **Switching** stays the button in each window.

*Steps 4 to 7*
- **The history** is one per window, kept for the session, with the same two buttons and the same keys; a key acts on the window that is open, and on the one in front when both are. What counts as a step and what happens to one that is filtered out now are today's rules; the start page counts as a category does, a search does not.
- **The buttons of features** (calendar, timeline) stand in the title bar next to the switch button, through the slot they use now, and open what they open now; a feature that is off has none. The search's options come as a small button in the search box, with today's menu.
- **The points** stand in the title bar, in the format and with the tooltip of today's; on Guild the guild's. While comparing, that place shows the other player's, as now.
- **The start page** (its bars go where today's go) is the *Summary* of each tab, the first line of the category list, and the window opens on it, as today's does. Its settings are today's. An earned achievement on it is a row like any other. Guild and Statistics have none. While comparing it stays the player's own.
- **Settings that are about today's art** (compact rows, the header's place, header styles, sizes, scroll speeds, spacing of the tabs) do not act on the modern window. Two do not come at all: compact rows and the merged header styles.
- **The window's size** is one the player drags at a corner, remembered as its place is, when choice D does not settle it otherwise.
- **The skins** come last, once the look is chosen, each as a part of its plugin (`AddPart`) and only through the marks the window offers for it. Parts today's window lacks get the look that skin gives such a part elsewhere.
- **Its section in the options** has the switch, the setting of step 3 and what is its own. The switch leaves the debug options then. Off by default at first, which Krowi can change with the yes. On Mists none of this shows, nor the notes that a setting does nothing in the modern window.

Brief check: 2026-12-29, Sonnet, 137 cases, 8 conflicts, 18 gaps; again on the changed text, 153, 5 and 12: all settled in the text. What a panel under the list does (H, second variant) is decided if Krowi picks it; the largest were a key and a setting that players would have seen before Krowi's yes

**Decided while building:** a click on the calendar's button loads `Blizzard_AchievementUI` when nothing did yet, as the button to today's window does: the calendar's list is built on its templates (step 4, 2026-12-29).

## Rollout
Steps 1 to 4 need no answer about the look: each is a branch on the one before, first on the branch of the player menu ([PR 611](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/611)), with its tests and reviews, and merges after its round in the game. Step 5 is built the same way in the first variant. Step 6 stays off `main` until everything else is there, since it shows players the switch. Step 7 waits for the look. Steps 2, 3, 4 and 5 change shared code and run on Mists too. No release is part of this.

## Undo
Revert the merge commits, newest first. With the switch off nothing of it is there. The new setting and the window's size are left behind unread; no saved data changes shape.

## Areas of concern
- Data leaving the machine, money, anything irreversible: none.
- Live devices: in-game runs on an idle PC by the workspace's rule.
- **Taint:** step 3 changes what the replaced functions do, without replacing more. The micro button's click and the key bindings run addon code already.
- **Secret values:** the player's own objectives; the taint review says whether the game can hide any.
- **Time in combat:** opening an achievement with hundreds of objectives makes its texts at the first click.
- **Background jobs that allocate:** `CRITERIA_UPDATE` comes often; heard only while an achievement is open in the shown window, at most once a second.
- **Clients:** Retail only; Mists runs for shared code.
- **Saved variables and migrations:** new settings only, no migration.
- **Every locale and player-facing text:** all 11 languages, the game's own texts where it has them.
- **Plugins and skins:** step 7.
- **Data snapshots and headless:** the data does not change; the headless model gets text sizes for the opened row.

### Rules nothing enforces
- That players do not get it before Krowi says so: step 6 is held back by hand.
- That a new way to open the window asks the setting: the review.

## Needs you
The choices H, I and J, from the page with screenshots, after those that are open now. At the end: whether players may have it, and whether it is on or off for them at first (off is the advice).

## Out of scope
- Mists and WoW Forever.
- Progress of another player per objective.
- Blizzard's own Achievements tab and buttons of outside addons on Blizzard's window.
- The settings of today's art, as listed.