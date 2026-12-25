# Plan: The world map button as a feature that switches off
Brief: [brief.md](brief.md). Status: in progress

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
- Pending.

## Follow-ups
None.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|
