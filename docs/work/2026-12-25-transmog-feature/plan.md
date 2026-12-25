# Plan: Transmog sets as a feature that switches off
Brief: [brief.md](brief.md). Status: done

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
- decided: the suites and matrix steps `Get-AffectedSuites.ps1` prints and no more, because what it leaves to the session is the load order and the shared load, which every one of those suites runs through, the help page's Show me, which the look covers, and the wait for item data (`Features/TransmogSets/Tooltip.lua`, `Create`), which the `isolation` scenarios `transmog-*` fire.

### In game (2026-12-25, Retail 12.1.7 and Mists 5.5.4)
Run on Krowi's go, who was away: the agent did the look from screenshots.
1. Before-run, Retail, on `main`'s build: `menu` 15, `tooltip` 6, `options` 44, `help` 5, `features` 34 passed, none failed.
2. This branch's build, the same suites: the same counts, `features` 41 with the new scenarios. None failed.
3. The look, Retail: the section, its card on Overview, the help page and Show me; a transmog tooltip and the menu with its sets. With Transmog Sets off and a reload: no transmog lines, no entry, no set data on the achievement, the rest of the menu there. With only the right-click menu off: the transmog lines stay, no menu opens.
4. Retail matrix, eight steps and fifteen suites, in two halves because the chat box refuses the whole line (`docs/backlog.md`): 1749 passed, 0 failed.
5. Mists matrix, eight steps and ten suites: 1309 passed, 0 failed.
6. Memory after a full collect on Retail, every feature on: 69202 KB on `main`'s build, 69241 KB on this one. With Transmog Sets off and one other feature on (four matrix steps): 67928 to 68256 KB; the features that were off with it count in that difference too.
7. BugGrabber: no error from this build on either client.
8. The feature switches and options of both clients, and the addon lists, are the same as in a copy made before the runs.
## Follow-ups
- The transmog lines on the small achievement buttons, the lines that land below the later sections on a first hover, and the matrix line that is too long for the chat box: `docs/backlog.md`.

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
