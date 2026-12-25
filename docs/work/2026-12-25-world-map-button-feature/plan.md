# Plan: The world map button as a feature that switches off
Brief: [brief.md](brief.md). Status: done

## Files that change
- `Features/WorldMapButton/` (new): `WorldMapButton.lua` (registration, `Start`), `Button.lua`, `ButtonMixin.lua`, `Button.xml` (were `Gui/WorldMapButton/`), `Options.lua`, `Help.lua`, `ShowMe.lua` (the map route from `Options/Window/Help/ShowMe.lua`), `Files.xml`.
- `Features.lua`: `Section.Joins` and `AddHelp`'s `Attach`.
- `Plugins/ElvUI/WorldMapButton.lua` (new, from `Plugins/ElvUI.lua`).
- `Gui/Gui.lua`, `Gui/FilesModern.xml`, `Gui/FilesClassic.xml`, `Options/General.lua`, `Options/Window/Map.lua`, `Options/Window/Help/Help.lua`, `Settings/Declarations.lua`: the parts that left.
- The languages: two texts out, the German name; the changelog.
- The suites `features`, `help`, `options`, `settings`, `worldmap`, `loader`, `popups`, `pictures`; the documents and rules that name the files.

## Order of work
1. The feature, the two registry parts, the tests, the documents, lint, the reviews, the pull request.
2. The calendar's branch starts on this one and the history's on the calendar's, each with a pull request of its own into `main`; the last holds all three, so one game test covers them. A failure in an earlier one holds the later ones back.
3. The game test, then the merges in that order.

## Risks
- **A player's choice is lost:** the key stays; the old file's values are compared by option (`old-file-same-values`, `renames-by-option`, which follow the two rows to their new place).
- **The minimap's setting greys out or disappears with the button's switch:** `options` `feature-sections`, `every-option-mapped`.
- **The see-through button over Show me stays over Blizzard's Settings:** `help` `map-showme-under-settings`, and the `options` suite's live clicks in the game, which now also expect no Show me while the feature is off.

## Proof
- Headless, Retail and Classic: `features`, `help`, `options`, `settings`, `worldmap`, `loader`, `popups`, `progress`, `isolation` pass; the whole-tree lint has only `main`'s own error (the unused text Report Achievement).
- Taint review: nothing new. Code review: no bug a player would notice; its findings below.
- Suites, decided: the ones `Get-AffectedSuites.ps1` prints, because the renamed files and the load order reach nothing else; the ElvUI part only by reading, because no Wrath client is installed.
- In game (2026-12-25, Retail 12.1.7 and Mists 5.5.4), one run for the world map button, the achievement calendar and the browsing history together: the affected suites in all 13 matrix steps (every feature on, off, and each alone), Retail 3,648 passed, Mists 3,399 passed, 0 failed, no error of the addon.

## Follow-ups
None.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|
| The switch's live scenario counted calls and never saw the button hide or show | `Tests/Features.lua`, `followswitch` | `.claude/rules/tests.md` |
| `docs/zone-decisions.md` and a header comment named the old files | both | none: fixed on the spot |
| The brief named a suite that does not exist | the brief | none: fixed on the spot |
