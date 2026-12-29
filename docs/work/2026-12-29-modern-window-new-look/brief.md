# Brief: A new look for the modern window, worked out as the mix
Asked by Krowi (maintainer), 2026-12-29: the look so far is old and nothing Blizzard would make if it redesigned the achievement window. Source: that answer, and two rough designs made in the game that day.
Status: draft

**Not decided yet.** Krowi chooses between *the wall* (browse by paintings), *the wide window* (categories, achievements and the opened one side by side) and a mix of the two. This paper works out the mix, so that a choice can be built without new questions. *If it is another answer* says what stays for each of the others. No code for the look is written before the choice.

## What you want and why
A window that looks as if Blizzard made it today, and that stays quick with every achievement in it. The data, tabs, search, filters, Compare and tests that are merged stay; what the player sees on top of them is new.

The mix in four steps, as a player goes through it:

1. **Home** opens: your points and progress, what you have almost earned, what is on now, what you earned last.
2. **Expansions** shows the wall: a painting per expansion with its percentage.
3. A click on one opens **the wide window** for that expansion: its categories on the left, the achievements in the middle.
4. A click on an achievement shows it large on the right. The path at the top (*Expansions > Wrath of the Lich King > Raids > Ulduar*) goes back to any step.

It is one window of one size; only what is in it changes. All of it, the pages without a painting and the narrow form included, was drawn in the game at that size on 2026-12-29 (a throwaway prototype, never merged). What that taught is worked in below.

## The facts it rests on
Counted on 2026-12-29 from the category snapshot (`.claude/tools/headless/snapshots/CategoryTree.Retail.txt`) and the game's tables on Retail (`.claude/skills/add-category-data/_lookup_rows.ps1`).

| What | Number |
|---|---|
| categories | 1551; Expansions 1254, Events 124, Specials 107, PvP 61 |
| levels below a tab | up to 5; 117 categories stand on the fifth (*Classic > Zones > Eastern Kingdoms > Stormwind City > Exploration*) |
| children of one category | up to 25 (the zones of the Eastern Kingdoms) |
| categories with achievements of their own and children too | 212, Ulduar among them: 73 of its own, and two old difficulties of 70 each |
| achievements in one category | 86 at most (The War Within's Delves). With small categories merged into their parent also 86; 22 of 845 pages have more than 50 |
| lists that get longer | the ones not in that tree: search results, Excluded, Uncategorized, the Watch List, the game's own categories on the Achievements tab, Guild, and Statistics with 2059 in all |

So 700 in one list happens, but never in a category of the addon's own.

## Decisions
Everything here is the session's proposal until the brief is signed.

### Where everything lives
| Today | In the mix |
|---|---|
| tabs along the bottom | icons down the right side, as in Blizzard's newest windows, the name in the tooltip. The player's order and hidden tabs hold. At about 66 units each, 12 fit the full height; what does not fit goes behind a last icon with a menu |
| Summary of each tab | **Home** is new and comes first: it is about everything. A tab's own Summary becomes the page the tab opens on (the wall for Expansions). The options for the Summary keep their meaning |
| Expansions | the wall, then the wide window for one expansion |
| Achievements (the game's own order) | the wide window; no paintings, because the categories have none |
| Events | the wide window. Its first page shows what is on now as cards, then the holidays |
| PvP | the wide window; battlegrounds with their loading picture where it can be shown, seasons as rows |
| Specials | the wide window with rows |
| Watch List, Current Zone, Selected Zone, Tracking, Excluded, Uncategorized | on the tabs the player chose for them, as now: at the top and the bottom of the category list. The wall has no such list, so there they are a line of small buttons under the title |
| Guild, Statistics | icons of their own; the wide window, with the game's categories on the left. Statistics has no right part and gives its width to the list |
| Compare | a mode, as merged. The other player's date stands on the card beside yours, both stand in the right part, and the wall and Home stay yours |
| a tab of a plugin | an icon too. A plugin gives a name but no picture (`Api/TabDataApi.lua`), so it gets its addon's own icon from the `.toc` (`IconTexture`), else a plain one. An optional picture can be added to the API later |
| calendar, timeline, points, history arrows, switch button | the title bar and the row under it, as merged |

### The wall and its paintings
**A wall is used only where nearly every tile has a painting of its own.** Everywhere else the page shows rows with a name and a bar, which look finished without one. A tile never gets a stand-in from somewhere else.

| Tiles | Painting | Seen in the game? |
|---|---|---|
| 12 expansions | a raid of that expansion, from the Adventure Guide. Which raid stands for which is a matter of taste and can be changed one by one | yes, in the rough design |
| Cross-Expansion, the 13th | the old loading picture of the Eastern Kingdoms (file 1498772, heroes around a map), without its border and logo. It closes the wall as one wide tile over what is left of the last row, so no cell stays empty. The world map of Azeroth was too empty | yes |
| 200 raids and dungeons used as categories | all 200 have one in the Adventure Guide | some |
| 18 of these, from The Burning Crusade | **they share 5 paintings**, one per place (Auchindoun, Hellfire Citadel, Coilfang Reservoir, Tempest Keep, Caverns of Time). They are the wings of one place, so the page shows that place's painting once, with its wings as rows below | no |
| 154 zones and continents | no painting; 153 have map art. A cut of the zone's own map (`C_Map.GetMapArtLayerTextures`, with what the player explored over it), darkened. It is the right picture and tells zones apart, but its place names are too small to read on a tile. To check in the build: that a tile whose map is still loading looks finished | yes |
| professions | no tiles. The right part shows Blizzard's own drawing of the profession (`Professions-Recipe-Background-<name>`), laid over itself to be bright enough. Archaeology has none | yes, Blacksmithing |
| pet battles, reputation, delves and the like | none: cards with the icon of the achievement | yes |
| holidays | four have the art of their boss in the group finder (Midsummer, Hallow's End, Love is in the Air, Brewfest), but it is too small for a tile. So a card with the holiday's icon, and no picture on the right | yes, Winter Veil |
| battlegrounds | all have a loading picture of their own; the border and logo are cut off. The newest (Deephaul Ravine, Slayer's Rise) stand in the later columns of `LoadingScreens` and show like the others | yes |

The Adventure Guide's paintings are small (about 307 by 228 usable points), so a tile is at most 300 wide. A larger one looks blocky, which the rough design showed. The large painting on the right is therefore faded out towards the text and never wider than about one and a half times that.

**Next to Blizzard's windows** (2026-12-29): a reviewer ranked the twelve prototype pages mixed with five of Blizzard's own. Ours came between Blizzard's best and weakest (5.6 to 8 of 10, against 5 to 8.5). It would take the raid and both walls for Blizzard's work and doubts the other nine: many numbers at once, or a plain picture. Weakest: the narrow raid, Professions and Cross-Expansion. It recognised Blizzard's five, so the test was not blind. Left for the build: the notch in the progress ring (Blizzard's own art), place names on the maps, and shared left and right edges for all parts of a page.

### Deep categories
- **The list on the left holds one expansion only,** with its painting and name on top. That takes one level away, leaving four: *Raids > Ulduar > a difficulty*, or *Zones > Eastern Kingdoms > a zone > Exploration*.
- Each level is 18 further in, with the same height and a smaller width. One path is open at a time, as merged. The list scrolls by itself to the open one.
- **The selected row is the page you look at.** In the rough picture *Raids* is lit while the page shows Ulduar: a mistake. Ulduar must be lit below *Raids*, and *Raids* only drawn as open.
- **A category with achievements and children** shows its achievements in the middle; its children stand on the left. One with children only shows them in the middle, and **never just repeats the list on the left**: children with a picture as tiles, small ones with their achievements under a heading each (Professions, a zone's Quests and Exploration). An expansion shows tiles for Zones, Dungeons and Raids, cards for the rest and its latest achievements; Cross-Expansion, whose children have no pictures, shows what is almost earned in all of them.
- With *merge small categories* on, the merged ones come under a quiet line with their name, as now.

### The opened achievement, and the empty space below it
The right part, from top to bottom: painting and icon, name, description, reward, objectives, the steps of its series or what it is needed for, the steps of its guide when there is one, who earned it and when. A line of buttons is fixed at the bottom: track, Watch List, link in chat, more. These are today's actions; the right-click menu keeps them all.

- Objectives go in two columns, one when a name does not fit, and the part scrolls by itself: some achievements have hundreds.
- **When little is left to show,** the space goes to the painting, which then stands taller, and then to the other achievements of the same meta or series. It is never padded with made-up text.
- **With nothing selected** it shows the category: painting, progress, and up to four you have almost earned there, counted as the numbers above count them. With fewer than three left, the latest earned fill the rest. A click on a category does not select an achievement by itself.

### Home
- **"Only Now" goes.** The heading becomes *Time Limited*: that text is already in all 11 languages and names the category below the Summary that lists what can be earned for a limited time, where a line under the cards then leads. *Limited Time* would say the same, but as a new text next to it, the two would look like different things.
- The cards show events that are on and have achievements, the one that ends first on top. With none, *Recent Achievements* takes the place; an empty block is not shown.
- **Almost There** is the only part whose work grows with the number of achievements, as it looks at the objectives of all that are not earned. So it is found once per session, the first time Home shows, spread over frames within the 4 ms a frame of `FillList.lua`, and kept. After that only the ones it shows are read again, and an earned one is replaced from the list it kept. Until it is there, the page shows the rest. It leaves out what can no longer be earned, what the filters hide and what the player excluded.
- A long name is cut with dots and never set in a smaller letter, which the rough picture does once.

### Long names and other languages
- A tile: the name on up to two lines, the percentage on a line with the bar, so that both never fight for one line. A row and a card: one line, cut with dots, the whole name in the tooltip and on the right. The large name on the right: up to three lines, nothing cut.
- Only Blizzard's font objects are used, so Korean, Chinese and Russian get the right letters. No height is typed for a text that can take a second line.
- No text stands on a bright part of a painting: the lower third is darkened first.
- **Proof before it merges:** the longest names of each language put through every kind of tile, row and card headlessly, and pictures in the game of one page with German and Russian names put in by hand.

### Search and filters
- **Typing always leads to the wide window,** from Home and the wall too: the results are the middle list, in the order of today's search. Emptying the box brings back the page that was there.
- The category list stays on the left, dimmed, without a selected row. **A click on a result shows it on the right and leaves the results standing.** That is new: now a click leaves the results. The path above the opened one leads to its category.
- No result: one line that says so, and the names of the search options that are off.
- The filter button has the same menu as now, on every page. The percentages of the wall and the list follow the filters, as today's counts do. When filters hide everything on a page, it says so in one line, with a button that shows all.

### Screens and UI scale
The wide window of the rough design is 1480 by 850 units; on a screen of 1440 high that came to about 1780 by 1020 points, so 1.2 a unit. That is the only measured screen; the others below are calculated, and step 1 of the rollout reads the size in the game at three UI scales. Blizzard's Transmogrify is larger, 1618 by 883 (`Blizzard_Transmog.xml`), and is shrunk when the screen is too small (`checkFit` with 200 and 140 of room, `FrameUtil.UpdateScaleForFitSpecific`). Shrinking alone is not good enough for long texts, so ours first gets smaller and only then shrinks:

| Room on the screen, in units | What the player gets |
|---|---|
| 1680 by 990 or more (calculated: a screen of 1920 by 1080 at the scale the game picks for it) | all three parts, 1480 by 850 |
| less wide | **the narrow form:** the right part is gone and an achievement opens in the list, as the merged window does. From 1300 wide down to 985 |
| less high | fewer rows, down to 640 high; everything scrolls |
| both, such as UI scale 1 on a wide screen (calculated: 1365 by 768) | the narrow form with fewer rows, not shrunk or hardly |
| less than 985 by 640 with the same room around it | the narrow form, shrunk to fit |

- The wall has five tiles in a row at full width and three in the narrow form; 13 expansions are then three or five rows, the last of which scroll.
- The player drags the size at a corner, and it is remembered with the place. Reaching 1300 wide switches between the two forms at once, with the same achievement open.
- Next to today's window there is no room for it on most screens, so the first time it opens in the middle.
- The window is never entered in Blizzard's list of windows (`UIPanelWindows`), as now. It works out its own scale.

### Speed
- **Only what is on the screen has a frame.** Every list, the wall included, is a list of rows that are used again while scrolling (Blizzard's scroll box, as merged). Where two cards stand side by side, the pair is one row; an opened card is a row of its own. The merged rules for keeping the place then hold unchanged.
- 73 achievements or 2000 cost the same to scroll. Finding is what costs: a search took 66 ms (146 the first time) and drawing its results 3 to 12 ms on 2026-12-28, and the game needs up to 2 ms for one entry of its own lists, so those fill over the frames (`FillList.lua`).
- The limits stay: at most 2 ms or 10% slower than today's window for the same action, 10 ms for what today's has no counterpart for. New scenarios: the largest category, a search for one letter, the wall's first opening, and 2000 rows scrolled from top to bottom.
- Paintings are asked for when their tile comes into view and never before the window opens. The game loads them itself, so a tile shows its frame and name first.
- **With the window off nothing changes:** only code and texts load, and nothing is created or registered until it is first switched on.

### What is kept of the merged code
| Kept as it is | Gets new clothes | Replaced |
|---|---|---|
| `Window`, `Switching`, `Choice`, `FillList`, `FilterButton`, `PlayerMenu`, `ModernWindow`; the data half of `Compare`, `Guild`, `Statistics`, `GameTabs`; everything in `Gui/` that both windows share | `Achievements` (a row becomes a card), `Categories` (one expansion, paintings), `Objectives` (stands on the right, or in the list in the narrow form), `Header`, `Search` (a click on a result), `Tabs` (icons at the side) | `Frame` (size, scale, the two forms), `StartPage` (Home and the wall) |

Of the scenarios in `Tests/Modern.lua`, those about what a list holds, the search, filters, Compare, Guild, Statistics, history and the ways to open stay as they are. Those about the shape change with it: `first-place*`, `tabs-fit`, `achievement-row-fits`, the `open-*` ones about the list moving (now for the narrow form), `search-click`, and the `start-*` ones. A changed one is changed on purpose in the step that changes it, never dropped to get it green.

The options page and help page (step 6 of [the earlier brief](../2026-12-29-modern-window-for-players/brief.md)) are built and wait; their texts are read again against the new look. The look choices A to J of the three earlier briefs lapse.

### If it is another answer
- **The wall alone:** no right part; an achievement opens in the list. The wall also leads through the levels below an expansion, where a page without paintings shows rows. Where everything lives, the paintings, Home, names, speed and the kept code stay; only the narrow form is built.
- **The wide window alone:** no wall. The list on the left starts with the expansions, so it has one level more. All else stays.
- **Neither:** the facts, the paintings that exist, screens and speed still hold; the rest goes.

## Done when
1. Krowi has chosen, and approved the built look in the game. Evidence: the answer, written here.
2. Every line of the first table under *Decisions* can be reached in the game. Evidence: a scenario per line.
3. No painting appears on two tiles of one page, and no tile is without one on a wall. Evidence: a headless check over all categories, on the ids.
4. The selected row on the left is always the category shown. Evidence: a scenario over every category of a tab.
5. No text is cut without its tooltip, in any language. Evidence: the longest names, headlessly, and the pictures.
6. It fits at 1920 by 1080, at 1365 by 768 units and at 1024 by 768 units. Evidence: headlessly at each size, and one picture in the game of each form.
7. The speed limits above hold, and with the switch off nothing is slower and no frame exists. Evidence: the times in the `modern` and `window` suites and the `memory` suite.
8. The merged scenarios pass, apart from the ones named above.

## Rollout
Each step is a branch of its own with tests and review, for Retail, with the switch in debug mode only. No release is part of this.

1. A look in the game at what the paintings table still marks "no" (the shared paintings of The Burning Crusade) and at the size of the screen in units. The rest was seen on 2026-12-29.
2. The frame: size, scale, the two forms, the icons at the side.
3. The list on the left and the cards.
4. The opened achievement on the right.
5. The wall.
6. Home.
7. Search, Compare, Guild and Statistics in the new clothes.
8. The waiting options and help page, then the skins of ElvUI, GW2_UI and EllesmereUI.

Krowi looks after step 5, before the whole test round.

## Undo
Revert the merge commits, newest first. The window stays off for players all along. The remembered size is left behind unread.

## Areas of concern
- Data leaving the machine, money, anything irreversible: none.
- **Taint:** nothing new is hooked or replaced. `EJ_GetInstanceInfo` reads the Adventure Guide without opening it; that it does not disturb the open Adventure Guide is checked in step 1.
- **Secret values:** as merged.
- **Memory while open:** paintings are the first large pictures this addon shows; measured after a walk over the whole wall and every raid.
- **Background jobs:** none new while the window is closed; *Almost There* stops when it closes and goes on at the next opening.
- **Clients:** Retail only. Older clients lack part of the art.
- **Saved variables:** the size, next to the place. No migration.
- **Every locale and player-facing text:** few new ones, in all 11 languages.
- **Plugins and skins:** a plugin's tab works unchanged; skins come last.

### Rules nothing enforces
- That a painting suits its tile: Krowi's eye.
- That players do not get it before Krowi says so: the switch is held back by hand.

## Needs you
The choice: the mix (advised), the wall, the wide window, or neither. It has been asked.

## Out of scope
Mists and WoW Forever; a size or look of its own per tab; new art that is not in the game.