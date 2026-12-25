# Brief: The achievement calendar as a feature that switches off
Asked by Krowi. Source: the feature split, after docs/work/2026-12-25-world-map-button-feature; the second of its last three pieces, before the browsing history.
Status: done, signed (agent, 2026-12-25)

## What you want and why
The achievement calendar (the month view of earned achievements, opened by the calendar button on the achievement window's header) is made for every player when the window loads: a frame with 42 day buttons and a side window. Wanted: the calendar as its own feature with one switch, on by default, built the same way as the features before it. Off at login or reload means neither the button nor the frame is made that session. Settings keep their values. It is not a clean split: the event timeline's button (Event reminders) hangs on the calendar's button, so the window gets a row of header buttons that both fill.

## Done when
1. A new setting, on by default for every profile, new and old, is the calendar's switch. It takes a reload, as its description says. Evidence: `features` `AchievementCalendar-default`, `-started`; `settings`.
2. Switch off at login or reload: no calendar button, no calendar frame, no listener of the calendar's, and Blizzard's calendar is not loaded to learn the first day of the week. The achievement window opens and works without them. Evidence: `features` `-headerbutton`, `-movable`, `-load`; in game.
3. Switch on: the button, the calendar, its side window, its place on the screen and Escape work as before, and the header looks as before with the event timeline's button on or off. Evidence: `escape`, `timeline`, `settings`; in game.
4. The achievement window has one row of header buttons. A feature adds its button to the row; the row puts the first one right of the achievement points and each next one after it; on Classic the second one goes right of the search box. Neither the row's code nor a feature names the feature another button is from. Evidence: `isolation` `header-row*`; the `feature-boundary` rule.
5. With the calendar off and Event reminders on, the timeline's button is the first of the row and stands where the calendar's button stands at offsets 0, on Retail and Classic. With both on, Classic keeps the timeline's button right of the search box, where there is room. Evidence: `timeline`; in game on both.
6. The options window keeps its section Calendar, in its place. It starts with the switch, then every setting of the calendar: the month lock settings, the first day of the week, the scroll speed, and, moved here from the section Window, the button's horizontal and vertical position and remembering or resetting the calendar's place. All but the switch are greyed while the switch is off as saved now, the way every feature's rows are, whether or not it started. Every key and value stays. Evidence: `options` `feature-sections`, `every-option-mapped`; `settings` `old-file-same-values`.
7. Changing the button's position, the first day of the week, the scroll speed or Make windows movable still acts at once on a made calendar, also through a settings-profile switch, copy or reset, and does nothing without one. Evidence: `settings` `profile-switch-window`, `profile-switch-before-load`.
8. A profile without a first day of the week gets the game's at login while the calendar is on, as before, and at a profile switch or reset at once when Blizzard's calendar is loaded, else at the next login. With the calendar off the setting stays unset and its row shows no day, and the next login with the calendar on fills it. Evidence: `settings`.
9. The help page Achievement Calendar and its Show me work as before in a session the feature started in; otherwise the page says it is off (or could not start) and has no Show me. Evidence: `features` `-help`; `help`.
10. The ElvUI, GW2_UI and EllesmereUI skins dress the calendar and its button only while it is started, place the header row themselves where they did, and give no error with the calendar off, the timeline's button then standing first in their row. Evidence: `features` `header-row-<skin>`, each skin over a stand-in of its addon; the skins are not run in the game.
11. No other code calls the feature or reads anything its files define; every text is in all 11 languages; no migration, and data files and snapshots are unchanged. Evidence: the `feature-boundary` and `feature-texts` rules, `git diff`.
12. In game on Retail and Mists the affected suites and matrix steps pass without an error of the addon. Evidence: their runs, together with the features before and after this one.

## Decisions
Decided by the session:
- **A row of header buttons in the slots** (`addon.Slots.HeaderButtons`), read by the window when it loads. An entry makes its button and may give offsets for its place; the calendar's come from its two settings. The alternative, an invisible anchor the calendar leaves behind, would leave a hole where the calendar was.
- **The place offsets belong to the calendar's button.** With the calendar off they do nothing, so the timeline's button is not moved by a setting of a feature that is off. With both on the timeline's button follows them on Retail, as before, since it stands after the calendar's.
- **A skin places the row, a feature's skin part dresses its button.** The three skins had the calendar's place and the timeline's anchor to it in two files; now each skin gives the row one placing function.
- **All the calendar's settings go into its section.** Four rows leave the section Window (offsets, remember, reset). One place for one feature, and a row that does nothing while the calendar is off is greyed where the switch is.
- **The movable windows** (`Gui/MovableFrames.lua`) stop naming the calendar: a feature adds its frame to them.
- **The first day of the week moves with the calendar,** with its load of Blizzard's calendar at login when the profile has none. Nothing else reads that setting.
- **The switch is `calendar.enabled`,** beside the keys the calendar had.
- **Earned achievements per date** (`SavedVariables/`) and the month names stay the core's.
- **A start that fails** counts as off, as for every feature, and its button leaves the row. Frames and hooks made before the error stay, as the registry has it. A button that raises when the window makes it costs only itself: the next one takes its place, and the calendar still counts as started.
- **Reset position without a made calendar** (the switch off, or on but not yet reloaded) saves the first place, and the calendar opens there.
- **The row is read once, when the window loads.** Any change to a switch that fills it takes the reload its description names. An entry is added once, by its feature's `Start`; the slot does not look for doubles.
- **The game test** runs on Retail and Mists, the installed clients the addon supports.

Brief check: 2026-12-25, Sonnet, 73 cases, 3 conflicts, 7 gaps: the conflicts settled in Done when 4 and 6 and in the before-run line below, the gaps in Done when 8 and the three decisions above.

## Rollout
1. A pull request into `main`, on top of the world map button's branch; the browsing history's builds on this one.
2. One game test on an idle PC for all three, then the merges in order. It ships with 108.2; the release stays Krowi's.

## Undo
Revert the merge commit. The switch then does nothing and stays in the settings file; every other key is unchanged.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: the button stays a child of Blizzard's header with no field set on it, and the one hook on Blizzard's window (its OnShow, for the day on the button) moves as it is. The taint review reads the row.
- Saved variables and migrations: one new key with a default; none moves.
- Every locale: the switch, the card and the texts in all 11.
- Background jobs that allocate: none new.

### Rules nothing enforces
- The in-game before-run on GUI work: it is the run of docs/work/2026-12-25-guides-feature, the same day; since then only the world map button moved, which the suites cover.

## Needs you
None. The plan for the header row was reported before the build.

## Out of scope
- How the calendar looks and what it shows.
- The browsing history's buttons, which stand in another part of the header.
