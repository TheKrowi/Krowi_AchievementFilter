# Inventory: today's window against the modern one
For [brief.md](brief.md). Made on 2026-12-29 from the lists in the code, not from memory: the settings (`Settings/Declarations.lua`), the slots (`Slots.lua`), every caller that opens the window, the feature folders, the skins' functions and the scenarios of the suites. *Now* is the modern window with [PR 610](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/610) and [PR 611](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/611). *Step* is the brief's; *no* means it does not come, with the reason in the brief.

## Settings
| Setting | Now | Step |
|---|---|---|
| `achievements.hideDateCompleted` | works | |
| `achievements.objectives.forceTwoColumns`, `...Threshold`, `...criteriaBehaviour` | no objectives | 1 |
| `achievements.showTemporarilyObtainableIcon`, `showWarbandIcon` | missing | 2 |
| `achievements.showAllianceFactionIcon`, `showHordeFactionIcon`, `factionIconAlpha` | missing | 2 |
| `achievements.temporarilyObtainableHeaderColors`, `warbandHeaderColor` | missing | no, icons instead |
| `achievements.compact`, `centerHeader` | missing | no |
| `categories.excluded.*`, `trackingAchievements.*`, `watchList.*`, `shownOnTab`, `mergeSmallThreshold`, `tooltip.showNotObtainable` | works | |
| `categories.mergedHeaderStyle`, `mergedHeaderAlignment` | one quiet style | no |
| `categories.indentation`, every `mouseWheelPanScalar` | own fixed values | no |
| `filtering.resetFactionFilters` | works | |
| `keys.modifiers.*` | works; a test of the real effect is owed | 2 |
| `searchBox.clearOnRightClick`, `excludeExcluded`, `minimumCharactersToSearch`, `onlySearchFiltered` | works | |
| `searchBox.numberOfSearchPreviews` | no preview list (choice F) | with F |
| `searchBox.showAllResultsInCategory` | about today's *Search Results* | no |
| `summary.numAchievements`, `autoNumAchievements` | works | step 5 |
| `tabs.order`, `tabs.show` | works | |
| `tabs.spacing`, `window.centerHeader` | own layout | no |
| `window.movable` | works | |
| `window.achievementFrameHeightOffset`, `achievementsFrameWidthOffset`, `categoriesFrameWidthOffset` | own fixed size (choice D) | 6 |
| `window.rememberPosition.achievementWindow` | always remembered | no |
| `window.microButtonTab`, `resetViewOnOpen`, `toggleWindow` | works, with step 3 | 3 |
| `window.tabPriority.*` | works, in the shared selection | |
| `window.pointsFormat`, `tooltips.points.*` | works | step 4 |
| every other `tooltips.*` | works, the same tooltip | |

## Slots a feature uses on the window
| Slot | Used by | Now | Step |
|---|---|---|---|
| `AchievementMenu`, `RowModifiers`, `TooltipSections`, `TooltipObjectives`, `IconClicks`, `AchievementData` | Right-click menu, Pop Out, Reward preview, Guides, Pet battle links, Transmog sets, Obtainability report | works | |
| `RowIcons` | Guides, Reward preview | missing | 2 |
| `RowBlocks` | Guides | missing | 2 |
| `RowParts` | Right-click menu's button | missing | no |
| `HeaderButtons` | Calendar, Event reminders' timeline | works | step 4 |
| `TabFrames`, `SelectionWatchers` | Browsing history | works | step 4 |
| `MovableFrames` | Calendar | not about this window | |

## Ways to open or to go somewhere
Today every one of these means today's window. All are step 3.

| Way | Through |
|---|---|
| the keys for Guild, Achievements, Expansions, Events, PvP, Specials | `Bindings.xml`, `KrowiAF_ToggleAchievementFrame` |
| the key for Current Zone; the map button | `KrowiAF_OpenCurrentZone`, `KrowiAF_SelectCategory` |
| the keys back and forward | Browsing history (step 4) |
| the micro button | `Globals.lua`, `ChangeAchievementMicroButtonOnClick` |
| the minimap icon and the addon compartment | `Icon.lua` |
| a click in the tooltip of a chat link | `FloatingAchievementTooltipMixin.lua` |
| *Go to* and *other locations* in the right-click menu | `RightClickMenu/AchievementMenu.lua` |
| a click on a Pop Out | `AchievementPopoutMixin.lua` |
| a click on a reminder | `EventReminders/AlertFrame/AlertFrameMixin.lua` |
| a click on a row of the calendar | `AchievementButtonLightMixin:OnClick`, `Windows.Of` |
| *Show me* in the help | `Options/Window/Help/ShowMe.lua` |
| Blizzard's toast, tracker, guild news, collections, the game's own key and `/achievements` | `AchievementFrame_ToggleAchievementFrame` and `AchievementFrame_SelectAchievement`, replaced by the addon already |
| other addons | the public functions in `Api/API.lua` |

## The parts of the window
| Today | Now | Step |
|---|---|---|
| tabs of the addon and of plugins, Guild, Statistics | works | |
| Blizzard's Achievements tab, tabs of outside addons on Blizzard's window | missing | no |
| category list: fold, select, counts, tooltip with bar | works | |
| achievement list: order, merged groups, empty texts, keeping its place | works | |
| filter menu, search with results | works | |
| a search's short list of hits; a button with the search's options | results in the list; no button | with F; 4 |
| Compare | works, with more tabs than Blizzard's | |
| row: icon, name, description of two lines, points of the series, date, half earned | works | |
| row: reward, whole description, objectives, series | missing | 1 |
| row: the plus or minus that says there is more | missing | 1, with choice H |
| row: guild achievement opens | tooltip | no |
| row: box to track with | check only | 2 |
| Summary: latest achievements, total and bars per category, click to the category | works | step 5 |
| the character's and account's points, with the list of characters | works | step 4 |
| moving, remembering the place, Escape, X | works | |
| size by the options | fixed | 6 |
| Screenshot help pages, *Show me* | today's only | 6 |

## Skins
Each of the three has functions for: tabs, category rows, achievement rows, objectives and their bars, the light rows of the Summary, its bars, headers, the filter button, the search box with its options and results, the points header and static frames, and, as parts, the calendar, the browsing history, the reminders, Pop Out and the map button. The modern window needs the first group once, for its own frames: step 7. ElvUI: `Plugins/ElvUI.lua`; EllesmereUI: `Plugins/EllesmereUI.lua`; GW2_UI: `Plugins/GW2_UI/GW2_UI.lua`.

## Scenarios of today's window with no counterpart yet
- `earn-summary` and the other `-summary` and `-onsummary` ones (`window`), `summary-total`, `summary-tooltip` (`progress`): step 5 (`start-*`).
- `objectives-apart` (`window`), `meta-row-height` (`navigation`): step 1.
- `row-60962`, `row-option-off`, `row-npc-name-arrives` (`guide`): step 2.
- `current-zone-key-during-data-load`, `earn-select-closed`, `earn-select-open-hidden` (`earned`): step 3.
- `arrows-beside-list-*`, `history-tooltip-unknown-achievement` (`navigation`): step 4.