# Brief: Transmog sets as a feature that switches off
Asked by Krowi. Source: Krowi's answer on 2026-12-24 to "Make transmog sets their own feature that players can turn off?".
Status: done, signed (agent, 2026-12-25)

## What you want and why
Some achievements ask for a transmog set. For those the addon shows, on Retail, which pieces of each set the character has collected in the achievement's tooltip, and lists the sets under Transmog Sets in its right-click menu. Today the tooltip part is the core's, the menu entry is the right-click menu's, and nothing turns them off. Wanted, in Krowi's words: "Yes, their own feature. One switch, on by default, controls the transmog lines in the tooltip and the Transmog Sets entry in the right-click menu".

"Transmog lines" below: the lines per item slot under Objectives progress, or the two red lines when no set suits the character's class.

## Done when
1. The options window has a section Transmog Sets with a switch, on by default for new and existing players. A change takes effect after a reload, as every feature's switch. Evidence: `features` scenarios `default`, `started`; the `options` suite.
2. Switch off: no transmog lines, no Transmog Sets entry, and the login load does not process the transmog set data: no achievement gets its sets, also not from another addon that calls `KrowiAF.AddTransmogSetData`. Evidence: `features` scenarios for the tooltip slot, the menu entry and the data; `loader` scenario `kind-of-a-feature`.
3. Switch on: the tooltip and the menu read as before this change, line for line and in the same place. Evidence: the existing `tooltip`, `menu` and `isolation` scenarios with unchanged `Recorded` values; for the place, `features` `TransmogSets-ownmenuentry`; for the red lines and the checks before them, `isolation` `transmog-no-usable-set` and `objectives-slot-gates`.
4. The two features do not depend on each other: with the right-click menu off the transmog lines stay; with Transmog Sets off the rest of the menu stays. Evidence: `features` scenario with one of the two off; in game the matrix step TransmogSets-alone.
5. Open Collections Journal moves to the new section and keeps the value a player saved. Evidence: its key is unchanged; the `settings` scenario `moved-choice-kept`.
6. No other code calls the feature or reads anything its files define; the name of the data table and texts about transmog sets are not that. Evidence: the `feature-boundary` rule.
7. Every text the feature shows is in all 11 languages. Evidence: the `feature-texts` rule.
8. The transmog data files and both snapshots are unchanged, and `Check-TransmogSets.ps1` answers as it does on `main`. Evidence: `git diff`, the snapshot rules, the script's output.
9. In game on Retail and Mists the affected suites and the matrix pass, without an error of the addon; the known blocked-action risk of Open Collections Journal is no part of it, as no test clicks it for real. A failure is fixed before the merge. Evidence: their runs. Not run yet: the pull request stays open until Krowi gives the game turn.

## Decisions
None for Krowi: the switch, its default and what it controls are his answer above. Decided by the session:
- **An achievement that asks for a set, with the feature off,** is shown like any other: Objectives progress lists the criteria the game gives for it, and is absent when the game gives none.
- **A new slot, `Slots.TooltipObjectives`,** since no slot reaches the tooltip. An entry says which achievements it handles and adds the lines under the Objectives progress header in place of the criteria. The core keeps the header and the checks before it (the two tooltip settings, no longer obtainable), which were the same in both files. An entry that raises is reported and costs only its own lines, as in the other slots: raised while asked, the criteria show; raised while adding, the header and the lines added so far stay.
- **The data kind belongs to its feature:** a feature adds its description through the registry (`Features.AddDataKind`), and the loader leaves out a kind whose feature did not start, by its switch or by an error. It loads after the core's kinds instead of between pet battle links and guides; it reads achievements only, so the order between them changes nothing.
- **The table the data files fill, `KrowiAF.TransmogSetData`, stays in `Api/`,** as the files write to it whatever the switch. With the feature off the files are still read, but nothing is done with them.
- **A start that fails** counts as off: the registry takes the feature's tooltip and menu entries out again, reports the error and says so on its help page; the row does not grey, as it follows the switch.
- **The menu without the entry** has no gap: entries have no dividers of their own, and Wowhead and More are always there.
- **The setting keeps its key** (`rightClickMenu.transmogSets.openJournal`), its name and its description, so no migration. Its row greys out while the feature is off, as every feature's rows; it stays usable while only the right-click menu is off, as the other settings of that kind do (docs/backlog.md).
- **Place in the options window:** in the Achievement window group, right after Right-click menu, where the setting was.
- **Mists shows the section too,** as it shows Open Collections Journal today, though no Mists achievement asks for a set. Its help page says it is Retail's. There the matrix step TransmogSets-alone checks the switch, the slots and the help page; the check that needs a set is left out.
- **The help page's Show me** opens the tooltip of an achievement with a set the character can use, one not earned yet if there is one; without any, it opens nothing, as other pages do.
- **The right-click menu's help page keeps its Transmog Sets line:** it describes the menu with everything on.

Brief check: 2026-12-25, Sonnet, 54 cases, 3 conflicts, 8 gaps: all answered above

## Rollout
1. A pull request into `main`, open until the game test has run.
2. The game test, on Krowi's go. Then the merge.
3. The release, later and on Krowi's go.

## Undo
Revert the merge commit. No migration runs; a switch a player turned off stays in the saved settings, where nothing reads it.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: the menu entry's way to Blizzard's Collections window moves as it is, with its known cost (docs/work/2026-12-06-transmog-sets-taint) and its two lines in `Check-Repo.ignore`. No new hook, no new Blizzard call.
- Retail, Mists and Forever: the code runs on both; only Retail has the data. The addon does not load on Forever.
- Plugins and skins: BetterWardrobe serves the menu's click as before; no frame a skin touches changes.
- Saved variables and migrations: one new switch, no migration.
- Every locale: the new texts in all 11.
- Data snapshots: must not change (point 8).
- Background jobs that allocate: the wait for item data is listened to only while a tooltip waits, as before.

### Rules nothing enforces
- The in-game before-run on GUI work: not possible, as the game turn is not given. It is run with the game test, on `main` first.

## Needs you
The game test, asked for once the pull request is ready.

## Out of scope
- What the lines and the entry show, their known oddities (S-032 and S-061 in `docs/rebuild-suggestions.md`) and the transmog data.
- Other parts of the core that may become features.
