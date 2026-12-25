# Brief: Pet battle links as a feature that switches off
Asked by Krowi. Source: the feature split, after docs/work/2026-12-25-transmog-feature.
Status: done, signed (agent, 2026-12-25)

## What you want and why
The right-click menu of a pet battle achievement has an entry Xu-Fu's Pet Guides, with links to guides on wow-petguide.com. Its data loads and its entry shows for every player, and nothing turns it off. Wanted: pet battle links as their own feature with one switch, on by default, built the same way as Transmog Sets. Off means it does not show and its data is not processed. Saved settings keep their values and the data files keep their content.

## Done when
1. The options window has a section Pet Battle Links with a switch, on by default for new and existing players. A change takes effect after a reload, as every feature's switch. Evidence: `features` `PetBattleLinks-default`, `-started`; the `options` suite.
2. Switch off: no Xu-Fu's Pet Guides entry, and no achievement has links, also not from another addon that calls `KrowiAF.AddPetBattleLinkData`, `AddPetBattleLinkDatum` or `AddCriteriumChildren`; such a call does nothing and raises nothing. Evidence: `features` `-ownmenuentry`, `-menulinks`, `-processed`; `loader` `links-from-a-plugin`.
3. Switch on: the entry stands where it stood, after Transmog Sets and before More, opens the same page, and has the same lines under it. Evidence: `features` `-ownmenuentry`, `-menulinks` over every achievement with links; the code of the entry is moved, not changed.
4. With only the right-click menu off there is no entry, as before, and the links' data still loads. With only Pet Battle Links off, the rest of the menu and Transmog Sets stay. Evidence: `features` `without-RightClickMenu/`, `without-TransmogSets/`, `without-PetBattleLinks/`.
5. No other code calls the feature or reads anything its files define; the name of the data table and texts are not that. Evidence: the `feature-boundary` rule.
6. Every text this change adds is in all 11 languages; the lines under the entry are the game's and the data files' own, as before. Evidence: the `feature-texts` rule.
7. The data files and both snapshots are unchanged, and every setting a player saved keeps its value. Evidence: `git diff`, the snapshot rules, the `settings` suite.
8. In game on Retail and Mists the affected suites and the matrix pass without an error of the addon. Evidence: their runs.

## Decisions
Decided by the session:
- **There is no tooltip part.** The request names a tooltip section; the addon has never shown pet battle links in a tooltip, so the feature is the data and the menu entry. None is added.
- **The feature is called Pet Battle Links;** the menu entry keeps its name, Xu-Fu's Pet Guides.
- **The table the data files fill, `KrowiAF.PetBattleLinkData`, stays in `Api/`,** as the files write to it whatever the switch. With the feature off they are still read, but nothing is done with them.
- **The data loads after the core's kinds,** as the transmog sets do; it reads achievements only, so the order changes nothing.
- **A start that fails** counts as off, as for every feature (`.claude/rules/features.md`).
- **Place in the options window:** in the Achievement window group, between Transmog Sets and Obtainability Report. The section has the switch only.
- **The help page's Show me** opens the right-click menu of an achievement with links, one not earned yet if there is one. Which one of several is not fixed. With the right-click menu off, or no such achievement, it opens nothing and the options window comes back. With Pet Battle Links off the page has no Show me and says the feature is off, as every feature's page.
- **Every client the addon loads on** has the feature, Mists too: the Mists of Pandaria achievements have links there.
- **Links another addon adds after the login load** show the next time the menu opens, as before, while the feature is on.

Brief check: 2026-12-25, Sonnet, 46 cases, 2 conflicts, 5 gaps: all settled in the text above

## Rollout
1. A pull request into `main`.
2. The game test on an idle PC, then the merge. It ships with 108.2; the release stays Krowi's.

## Undo
Revert the merge commit. No migration runs; a switch a player turned off stays in the saved settings, where nothing reads it.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint and secret values: the entry's code moves as it is; no new hook, no new Blizzard call.
- Saved variables and migrations: one new switch, no migration.
- Every locale: the new texts in all 11.
- Background jobs that allocate: none.

### Rules nothing enforces
- The in-game before-run on GUI work: it is the run of docs/work/2026-12-25-transmog-feature, the same day on the code this starts from.

## Needs you
None.

## Out of scope
- What the entry shows and the links themselves.
- Other parts of the core that may become features.