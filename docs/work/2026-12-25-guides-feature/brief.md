# Brief: Achievement guides as a feature that switches off
Asked by Krowi. Source: the feature split, after docs/work/2026-12-25-transmog-feature and docs/work/2026-12-25-pet-battle-links.
Status: done, signed (agent, 2026-12-25)

## What you want and why
An achievement guide shows as an icon on its row, a panel beside the row, a block under the objectives of the selected achievement, lines in the tooltip and a Guide submenu in the right-click menu. Each has a setting, but nothing turns guides off as a whole, and their data loads for every player. Wanted: achievement guides as their own feature with one switch, on by default, built the same way as Transmog Sets and Pet Battle Links. Off means none of these show and the guide data is not processed. Saved settings keep their values and the data files keep their content.

With it, from the backlog: a setting that only works through the right-click menu is greyed out while that menu is off.

## Done when
1. The options window's section Achievement guides starts with a switch, on by default for new and existing players. A change takes effect after a reload, as every feature's switch. The section keeps its place. Evidence: `features` `AchievementGuides-default`, `-started`; the `options` suite.
2. Switch off: no guide icon, no guide panel, no guide block, no guide lines in the tooltip, no Guide submenu; no achievement has a guide, also not from another addon that calls `KrowiAF.AddGuideData` or `KrowiAF.Guide`, and such a call raises nothing; the client is not asked for the guides' NPC names. Evidence: `features` `-ownmenuentry`, `-slots`, `-rowicon`, `-rowblock`, `-tooltip`, `-processed`, `-afterload`; `loader` `guide-from-a-plugin`.
3. Switch on: every one of them looks and works as before and stands where it stood: the icon after the core's icons and before the reward preview's, the tooltip lines after Most progress and before the debug lines, the submenu after Go to and before Pop Out. Evidence: the `guide` suite, unchanged in what it expects; `features` over the slots' order.
4. The other features do not depend on it: with only Achievement guides off, the event timeline's Shift click still places its waypoint, the reward preview still opens beside its row, and the rest of the right-click menu stays. With only the right-click menu off, guides show everywhere else. Evidence: the `timeline` suite and `features` with only Achievement guides off, and with only the right-click menu off.
5. The Waypoint setting decides what the guides and the event timeline place, so it stays usable while guides are off, and its description names both. Every other guide setting is greyed while guides are off. Evidence: `options` `feature-sections`.
6. While the right-click menu's switch is off, three settings are greyed: Show in Right Click Menu (Achievement guides), Open Collections Journal (Transmog Sets) and Add To Right Click Menu (Instance Achievement Tracker plugin). Each says in its description that it works only while the right-click menu is on. They follow the switch as it is set, without a reload, as every greyed row does. Evidence: `options` `follows-the-menu`.
7. No other code calls the feature or reads anything its files define; the name of the data table and texts are not that. Evidence: the `feature-boundary` rule.
8. Every text this change adds or changes is in all 11 languages. Evidence: the `feature-texts` rule.
9. The data files and both snapshots are unchanged, and every setting a player saved keeps its value. No setting moves, so there is no migration. Evidence: `git diff`, the snapshot rules, the `settings` suite.
10. In game on Retail and Mists the affected suites and the matrix pass without an error of the addon. Evidence: their runs.

## Decisions
Decided by the session:
- **It is a clean split.** The achievement row changes in two places only: its icon goes through the slot the reward preview uses, and its one call for the guide block becomes a call to a new slot. How a row looks or grows does not change.
- **Two new slots in the core** (`Slots.lua`): the blocks a feature shows under a selected row's objectives, which return the height they add, and the sections a feature adds to the achievement tooltip. One entry that raises is reported and costs only itself.
- **Placing a waypoint becomes the core's** (`Gui/Waypoint.lua`), as the event timeline does it too, and a feature may not use another. Its setting stays declared in the core.
- **The registry knows which feature hosts a slot,** so a row can follow the right-click menu's switch without naming that feature.
- **The setting keys stay** (`guides.*`), and the switch is `guides.enabled`.
- **The section keeps its name, card and place** (after Reward Preview, before Calendar).
- **The table the data files fill, `KrowiAF.GuideData`, and the builder `KrowiAF.Guide` stay in `Api/`,** as the data files use them whatever the switch. With the feature off they are still read, but nothing is done with them.
- **The data loads after the core's kinds,** as the transmog sets do; it reads achievements only, so the order changes nothing.
- **The NPC names are asked for once the achievements are loaded,** a moment earlier than now, before the cache is built.
- **A start that fails** counts as off for what shows (icon, panel, block, tooltip, menu, data), as for every feature (`.claude/rules/features.md`). Greyed rows follow the saved switch, not the start: after a failed start with the switch on they stay usable, for the guides' rows and for the three that follow the right-click menu. The same holds between a click on a switch and the reload, which `docs/backlog.md` already lists for every feature.
- **The help page's Show me and its line that the feature is off** follow what runs, not the switch as set, as for every feature.
- **A guide another addon adds after the data load** works, but its NPC names are not asked for ahead, as today; the data's English name stands in until the client has it.
- **The data files stay where they are,** with the other data of their expansion.
- **Mists has the feature too, as it has the settings today,** though no guides exist there. Its help page gets the line that only Retail has these achievements, and no Show me, as today. With guides off, the line that the feature is off comes on top and the other stays.
- **The Show me scene stays the same:** Legendary Research of the Ebon Blade with its panel open. With guides off the page has no Show me and says the feature is off.
- **The help pages of Achievements and the right-click menu** keep naming guides, as a player sees them with everything on.

Brief check: 2026-12-25, Sonnet, 76 cases, 2 conflicts, 4 gaps: all decided above (what a failed start and a switch not yet reloaded mean, late guides, the Mists help page, where the data files stay).

## Rollout
1. A pull request into `main`.
2. The game test on an idle PC, then the merge. It ships with 108.2; the release stays Krowi's.

## Undo
Revert the merge commit. No migration runs; a switch a player turned off stays in the saved settings, where nothing reads it.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: the code moves as it is; no new hook, no new Blizzard call. The taint review reads the waypoint calls and the panel.
- Saved variables and migrations: one new switch, no migration.
- Every locale: the changed text in all 11.
- Background jobs that allocate: none new; the panel's events move with it.

### Rules nothing enforces
- The in-game before-run on GUI work: it is the run of docs/work/2026-12-25-pet-battle-links, the same day on the code this starts from.

## Needs you
None.

## Out of scope
- What a guide says and how it looks.
- The other guide notes in the backlog: the side panels' order on Escape, the translations review and the twelve Raise an Army guides.
