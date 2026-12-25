# Brief: The world map button as a feature that switches off
Asked by Krowi. Source: the feature split, after docs/work/2026-12-25-guides-feature; the first of its last three pieces, before the achievement calendar and the browsing history.
Status: done, signed (agent, 2026-12-25)

## What you want and why
The achievement button on the world map can be hidden with the setting Show world map icon, but it is made for every player, and it recounts its map only to find it is hidden. Wanted: the button as its own feature with one switch, on by default, built the same way as Achievement guides. Off at login or reload means the button is not made that session. Saved settings keep their values: a player who hid the button keeps it off.

## Done when
1. The setting Show world map icon becomes the feature's switch, with its saved value: hidden stays off, shown stays on, new players get it on. Evidence: `features` `WorldMapButton-default`, `-started`; the `settings` suite's old files read by option.
2. Switch off at login or reload: no button is made, nothing hooks the map for it (the library hooks only when a button is added), and the map works as without the button. Evidence: `features` `-made`, `-load`; in game.
3. Switch on: the button looks, counts, clicks and shows its tooltip as before, on Classic also in front of the map at every size. Evidence: the `worldmap` and `progress` suites, unchanged in what they expect; `loader` `map-button-during-data-load`.
4. Turning the switch off while the button exists hides it at once, and turning it back on shows it again, as the setting did. Where the button was never made since the last reload, turning the switch on takes a reload, which the switch's description says. A shown button counts its map again when it comes back. A switch, copy or reset of the settings profile follows the same rule. Evidence: `settings` `profile-switch-window`; `features` `-followswitch`.
5. The options window keeps its section World map and minimap, in its place. Under World map it starts with the switch, then Add addon name to world map icon, greyed while the switch is off as saved now; its value is kept. The minimap's setting stays there, is the core's, and is never greyed by this switch. Evidence: `options` `feature-sections`, `every-option-mapped`.
6. The section's help page and its Show me work as before in a session the feature started in. In one it did not start in, the page says it is off (or could not start) and has no Show me, until the next reload. Evidence: `features` `-help`; `help` `map-showme-under-settings`.
7. The ElvUI fix for the small world map (Wrath only) reaches the button only while the feature is started, and gives no error without it. Evidence: the code; no Wrath client is installed.
8. No other code calls the feature or reads anything its files define. Evidence: the `feature-boundary` rule.
9. Every text of the feature is in all 11 languages; the two texts nothing reads any more (Show world map icon and its description) are gone from all of them. Evidence: the `feature-texts` and unused-text rules.
10. No setting moves, so there is no migration, and the data files and snapshots are unchanged. Evidence: `git diff`, the `settings` suite.
11. In game on Retail and Mists the affected suites and matrix steps pass without an error of the addon. Evidence: their runs, together with the two features that follow.

## Decisions
Decided by the session:
- **The old setting is the switch** (`worldMap.showIcon`), as Event reminders did with its own. A second switch above it would be two settings for one thing. Its row now reads Enable, as every feature's.
- **A feature may join a section of the core** (`Features.lua`, `Section = {Joins = id}`): its group goes on top of that section. The section holds the minimap's setting too, which is the core's, so the section stays the core's and the player finds both where they were.
- **The map's Show me moves with the feature.** The secure button over Show me exists only to show this button. The registry gets a way for a help page to wire a Show me of its own kind (`AddHelp`'s `Attach`), called only while the feature is started.
- **The button is made at the feature's start,** a moment before the plugins load instead of after, in the same step of the load.
- **The button is `addon.WorldMapButton.Button`.** `addon.Gui.WorldMapButton` and `addon.WorldMapButtons`, which nothing else reads, go.
- **A start that fails** counts as off, as for every feature (`.claude/rules/features.md`).
- **Started counts for the session.** The help page, its Show me and the ElvUI fix go by whether the feature started, not by the switch as it stands now, as in every feature. A switch turned off mid-session hides the button and stops its count; the map's hook stays until the reload, as it did.
- **Combat and an open help page** are untouched: Show me's own rules move with it unchanged.
- **The Selected Zone category stays the core's.** Without the button nothing fills it from the map; it is empty as it is today with the icon hidden, and one filled before the switch went off keeps its content until the reload.
- **The side buttons of Event reminders on the world map** are that feature's and do not depend on this one.
- **The game test** runs on Retail and Mists, the installed clients the addon supports; Wrath and Cata share Mists' code but for the ElvUI fix.

Brief check: 2026-12-25, Sonnet, 46 cases, 4 conflicts, 11 gaps: fixed in Done when 2, 4, 5 and 6 or answered by the last decisions; a saved value that is no boolean is the settings store's (`store` suite).

## Rollout
1. A pull request into `main`; the calendar's and the history's build on this branch.
2. One game test on an idle PC for all three, then the merges in that order. It ships with 108.2; the release stays Krowi's.

## Undo
Revert the merge commit. No migration runs, and the switch is the setting older versions read too.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: the code moves as it is: one hook on the map (Classic), the library's own, the click's `HideUIPanel(WorldMapFrame)` and the secure button over Show me. The taint review reads them.
- Saved variables and migrations: none.
- Every locale: the feature's texts in all 11.
- Background jobs that allocate: none new; with the switch off the map's recount no longer runs at all.

### Rules nothing enforces
- The in-game before-run on GUI work: it is the run of docs/work/2026-12-25-guides-feature, the same day on the code this starts from.

## Needs you
None.

## Out of scope
- How the button looks and what it counts, and how much memory a continent's count takes (`docs/backlog.md`).
- The Krowi_WorldMapButtons library.
