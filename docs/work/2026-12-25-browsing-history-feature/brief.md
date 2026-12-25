# Brief: The browsing history as a feature that switches off
Asked by Krowi. Source: the feature split, after docs/work/2026-12-25-calendar-feature; the last of its last three pieces.
Status: done, signed (agent, 2026-12-25)

## What you want and why
The browsing history is the back and forward arrows on the achievement window and the list of achievements selected this session. Its code is spread over the core: a file at the root, a folder under `Gui/`, a call in the achievement list, a special case where the tabs are made, two key bindings that click the arrows by name, and lines in the three skins. Wanted: the browsing history as its own feature with one switch, on by default, built the same way as the features before it. Off at login or reload means the arrows are not made and nothing is recorded that session. Settings and key bindings keep their values.

## Done when
1. The feature's switch is the setting that always showed the arrows, `window.trackBrowsingHistory`, on by default; every profile keeps its value, with no migration. Evidence: `features` `BrowsingHistory-default`, `-started`; `settings` `old-file-same-values`.
2. Switch off at login or reload: no arrows, no record of a selected achievement, and the achievement window opens and works without them. Blizzard's Back button shows where it did with the setting off before: on Blizzard's tabs only. Evidence: `features` `-tabframe`, `-watcher`, `-load`; in game.
3. Switch on: the arrows look and stand as before on every tab (on Retail on the addon's own tabs only, where Blizzard's Back button gives way; on Classic in the header on every tab), and their click, their tooltip and what they record are as before. Evidence: `navigation`; `isolation` `history-walk`.
4. Turning the switch over in a session the feature started in hides or shows the arrows at once and stops or resumes recording, also through a settings-profile switch, copy or reset; the list is kept, and a selection made just before the switch went off is still recorded. Turned on in a session it did not start in, the arrows come with the next reload. Evidence: `isolation` `history-switched-off`; `settings` `profile-switch-window`; `navigation` `*-option-toggled`.
5. The two key bindings keep their command names and their names in the game's list, whether the feature is on or off. A press does what a click on the arrow does, also with the window closed or on another tab, where it opens the achievement as before. It does nothing and gives no error while the switch is off, before the achievement window was first opened, and at the end of the history, where it no longer moves the place in the list past the end. Evidence: `features` `-binding`, `-binding2`; `isolation` `history-*`; in game.
6. The achievement window has two more extension points: what a feature makes on it, with an optional frame the window shows on the addon's own tabs only, and who hears of an achievement selected in the list. An entry that raises costs only itself. The window no longer names the browsing history. Evidence: `isolation` `tab-frame-error`, `watcher-error`; the `feature-boundary` rule.
7. The options window has a section Browsing History in the Achievement window group, between Calendar and the Data Manager, with the switch as its only row; the old row leaves the section Window. Evidence: `options` `feature-sections`, `every-option-mapped`; `settings` `renames-by-option`.
8. The section has a help page. Its Show me selects an achievement and shows the back arrow's tooltip, in a session the feature started in; otherwise the page says the feature is off (or could not start) and has no Show me. With the switch turned off since the login, or without arrows because making them raised, Show me does nothing: it opens, selects and shows nothing. Evidence: `features` `-help`; `help`.
9. The ElvUI, GW2_UI and EllesmereUI skins dress the arrows only while the feature is started, and give no error without them. Evidence: `features` `header-row-<skin>`, each skin over a stand-in of its addon; the skins are not run in the game.
10. No other code calls the feature or reads anything its files define (the key bindings reach it through the feature registry, by their command); every text is in all 11 languages; data files and snapshots are unchanged. Evidence: the `feature-boundary` and `feature-texts` rules, `git diff`.
11. In game on Retail and Mists the affected suites and matrix steps pass without an error of the addon. Evidence: their runs, together with the two features before this one.

## Decisions
Decided by the session:
- **The existing setting is the switch,** as for the world map button: it already meant "off", so a second one would leave players with two. Its row gets the registry's name and description, and its old name goes.
- **A section of its own** instead of a row in the section Window: every feature's switch is on top of a section, with its card and its help page. The line on the arrows moves from the Window help page to it.
- **Two slots, not the header row.** On Retail the arrows stand in Blizzard's strip above the list, not in the row of header buttons, and must hide on Blizzard's tabs; the row knows neither.
- **A press at the end of the history does nothing.** Before, the key moved the place past the end, and as many presses the other way were lost; the arrow itself is greyed there. A bug found on the way, fixed because the binding's code moves.
- **The skins failed with the setting off:** ElvUI's and GW2_UI's dressed arrows that did not exist. Fixed by their parts.
- **The arrows' frame names, their XML templates and the 0.1 s before a selection is recorded** stay: other addons' skins can name the frames.
- **A start that fails** counts as off, as for every feature. An error while the arrows are made costs only the arrows; the feature still counts as started, and the keys do nothing.
- **The game test** runs on Retail and Mists, the installed clients the addon supports.

Brief check: 2026-12-25, Sonnet, 68 cases, 1 conflict, 5 gaps: the conflict (the key bindings and "no other code calls the feature") is worded out in check 10; the gaps are answered in checks 2, 4, 5 and 8.

## Rollout
1. A pull request into `main`, on top of the achievement calendar's branch.
2. One game test on an idle PC for all three, then the merges in order. It ships with 108.2; the release stays Krowi's.

## Undo
Revert the merge commit. The setting keeps its value and works as before.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: the arrows stay children of Blizzard's header or strip, made at the same moment, with no new hook on Blizzard's code. The taint review reads it.
- Saved variables and migrations: no key added, moved or removed.
- Every locale: the section, the card and the help page in all 11.
- Background jobs that allocate: none; a selection is recorded only when the player selects.

### Rules nothing enforces
- The in-game before-run on GUI work: it is the run of docs/work/2026-12-25-guides-feature, the same day; since then only the two features before this one moved.

## Needs you
None.

## Out of scope
- Keeping the history over a login: category ids shift between releases, so it lives one session by design.
- How the arrows look.