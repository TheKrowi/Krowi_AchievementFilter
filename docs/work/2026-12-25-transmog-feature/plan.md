# Plan: Transmog sets as a feature that switches off
Brief: [brief.md](brief.md). Status: accepted

## Files that change
- `Features/TransmogSets/` (new): `TransmogSets.lua` (registration, `Start`, the usable-set check from `Globals.lua`), `Api.lua` (the data kind and `KrowiAF.AddTransmogSetData`), `Tooltip.lua` (was `Gui/AchievementTooltip/TransmogObjectives.lua`), `MenuEntry.lua` (was `Features/RightClickMenu/TransmogSets.lua`), `Options.lua`, `Help.lua`, `Files.xml`.
- `Features.lua`: `AddDataKind`. `Data/DataLoader.lua`: the features' kinds after the core's, left out while their feature is not started. `Slots.lua`: `TooltipObjectives`. `Gui/AchievementTooltip/Objectives.lua`: asks the slot.
- `Features/RightClickMenu/Options.lua`: Open Collections Journal and its header go.
- Five new texts in all 11 languages; the changelog.
- The suites `features`, `help`, `menu`, `options`, `tooltip` and their headless models, `isolation`, `loader`, `settings`; `client-env.lua`'s stand-in registry.
- `Check-Repo.ignore` and `Check-Repo.jobs`: the paths of the moved files, no wider exception.
- `docs/architecture.md`, `docs/backlog.md` (the entry this resolves goes), `docs/rebuild-suggestions.md`, `Tests/README.md`, `.claude/rules/features.md`.

## Order of work
1. The feature, the slot and the data kind; the suites' models on the new files with every `Recorded` value as it was.
2. The new scenarios, then the deliberate count changes: one option (the switch), one section, one help page, the kinds' order.
3. Documents, lint with the snapshots, the transmog check against the game database, the reviews, the pull request.
4. The game test, on Krowi's go, then the merge.

## Risks
- **In-game parts of `menu` and `tooltip` the headless run never executes:** every old name is searched for in `Tests/`, and a check that cannot run while the feature is off says so in its SKIP reason.
- **The stand-in registry hides a kind nobody registers:** the data snapshot loses its transmog lines then, and fails.
- **The order of the task groups changes:** transmog sets load after guides and zones; they read achievements only, and the snapshots hold the result.

## Proof
- Headless, both clients: every suite passes in the lint (`Check-Repo.ps1`, whole tree), and the data snapshots are unchanged. Its one error, the unused text "Report Achievement" (`Localization/enUS.lua`), is `main`'s own.
- New scenarios: `features` `TransmogSets-*` with every switch off, every switch on, and with only the right-click menu or only Transmog Sets off; `loader` `kind-of-a-feature`; `isolation` `objectives-slot`, `objectives-slot-gates`, `objectives-slot-error`, `transmog-no-usable-set`.
- `Check-TransmogSets.ps1` against build 12.1.7.71586: 77 achievements with a set group, 77 equal, the same answer as on `main`.
- decided: the suites and matrix steps `Get-AffectedSuites.ps1` prints and no more, because what it leaves to the session is the load order and the shared load, which every one of those suites runs through, the help page's Show me, which Krowi's look covers, and the wait for item data (`Features/TransmogSets/Tooltip.lua`, `Create`), which the `isolation` scenarios `transmog-*` fire.

### In game: owed, waits for Krowi's go
Not run: no build deployed, no client started. One client at a time, the look first. Times are estimates from earlier runs (a plain run of 5 suites took 6 minutes, 11 suites 11 minutes; six matrix steps were planned at 60 minutes a client).
1. Before-run, Retail, about 10 minutes: `main`'s build deployed, then `menu`, `tooltip`, `options`, `help`, `features`, to compare with.
2. Krowi's look, Retail, about 10 minutes, with this branch's build deployed: the Transmog Sets section, its card on Overview and its help page with Show me; a transmog tooltip and the right-click menu, also with Transmog Sets off and with only the right-click menu off. A change after the look comes before the rest.
3. Retail matrix, about 80 minutes: `Run-GameTests.ps1 -Matrix -Steps all-on, all-off, EventReminders-alone, ObtainabilityReport-alone, PopOut-alone, RewardPreview-alone, RightClickMenu-alone, TransmogSets-alone -Suites earned, events, features, filters, help, menu, merged, obtainable, options, popups, progress, schedules, special, timeline, tooltip`.
4. Mists matrix, about 80 minutes: the same steps with `-Suites features, filters, help, menu, merged, options, popups, special, timeline, tooltip -Client Classic`.
5. The memory after login, which the `features` suite records in those steps, compared with the feature off and on.

The matrix turns the feature switches of the current profile off and on and puts them back at its end. After the runs both clients hold this branch's build; the merge makes that `main`.
## Follow-ups
- The transmog lines on the small achievement buttons: `docs/backlog.md`.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|
| Taint review: no findings in this change | - | none: nothing to learn from |
| Taint review: the transmog lines may stay on "Collecting data" on the small achievement buttons (on `main` too, not seen in game) | not here | `docs/backlog.md` |
| Code review: no test holds the section's own checks (Past, Objectives progress off, completed) before the slot | `objectives-slot-gates` | `.claude/tools/headless/run-tests.lua` |
| Code review: no test holds the menu entry's place | `features` `TransmogSets-ownmenuentry` | `Tests/Features.lua` |
| Code review: the two red lines are untested | `transmog-no-usable-set` | `.claude/tools/headless/run-tests.lua` |
| Code review: the Overview card has no icon of its own | `Features/TransmogSets/Options.lua` | none: Krowi's look covers it |
| Code review: the help tells Retail players that only Retail has these achievements | a text of its own, shown on Mists only | none: one text |
| Code review: the help on the click is true only at the setting's default | `Help Transmog Sets Menu` names the setting's role | none: one text |
| Code review: Show me could open a tooltip without the lines | `Features/TransmogSets/Help.lua` | none: one page's own condition |
| Code review: stale comments and a backlog entry; the setting's move hidden under Added | those files, `_Packaging/Changelog.md` | none: corrected in place |
| Code review: "набор" beside "комплект" (ruRU), "Rechtsklick" beside "Rechts-Klick" (deDE) | not changed | none: older texts, and the new ones follow the feature's name |
