# Plan: Quieter headers for merged categories
Brief: [brief.md](brief.md). Status: draft

## Files that change
- `Gui/WindowFrames/AchievementsFrame/AchievementsFrame.xml`, `AchievementsFrameHeaderMixin.lua`: the looks and their layout.
- `Settings/Enum.lua`, `Settings/Declarations.lua`, `Options/Layout.lua`, `Options/Window/Map.lua`, `Localization/`: the option.
- `Plugins/ElvUI.lua`, `Plugins/GW2_UI/GW2_UI.lua`, `Plugins/EllesmereUI.lua`: hide the art through the header itself, so the lines stay.
- `Tests/CategoryHeaders.lua` (new): `/kafheaders`. `Tests/Merged.lua`: `window-looks`. The option counts in `Tests/Options.lua` and the runner.

## Order of work
1. The looks, the option, the test command; headless tests and lint.
2. Pictures in the game, flaws fixed, then Krowi's pick.
3. The looks not picked go, reviews, the affected suites, the merge.

## Risks
- **The list gives a row its width after the row is filled:** the header lays itself out again when its size changes.
- **A skin that strips every texture** would take the lines too, so the skins hide the art through the header.

## Proof
Pending the pick.

## Follow-ups
None yet.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|